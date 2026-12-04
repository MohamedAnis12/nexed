import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/utils/validators.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';

class ImportRow {
  ImportRow({
    required this.rowNumber,
    required this.name,
    required this.email,
    required this.phone,
    this.request,
    this.error,
  });

  final int rowNumber;
  final String name;
  final String email;
  final String phone;
  final SignUpRequest? request;
  final String? error;

  bool get isValid => request != null;
}

class ExcelImport {
  ExcelImport(this.rows);

  final List<ImportRow> rows;

  List<ImportRow> get valid => rows.where((r) => r.isValid).toList();
  List<ImportRow> get invalid => rows.where((r) => !r.isValid).toList();
}

class ImportResult {
  ImportResult({
    required this.rowNumber,
    required this.name,
    required this.success,
    required this.message,
  });

  final int rowNumber;
  final String name;
  final bool success;
  final String message;
}

class StudentsImportService {
  StudentsImportService({SignUpService? signUpService})
    : _signUp = signUpService ?? SignUpService();

  final SignUpService _signUp;

  static const List<String> requiredColumns = [
    'name',
    'email',
    'password',
    'national_id',
    'phonenumber',
  ];

  static const List<String> optionalColumns = [
    'role',
    'birth_day',
    'birth_month',
    'birth_year',
    'address',
    'gender',
  ];

  static const Map<String, String> _aliases = {
    'name': 'name',
    'fullname': 'name',
    'studentname': 'name',
    'email': 'email',
    'password': 'password',
    'nationalid': 'nationalid',
    'nid': 'nationalid',
    'phonenumber': 'phonenumber',
    'phone': 'phonenumber',
    'mobile': 'phonenumber',
    'role': 'role',
    'birthday': 'birthday',
    'birthmonth': 'birthmonth',
    'birthyear': 'birthyear',
    'address': 'address',
    'gender': 'gender',
  };

  static const List<String> _requiredKeys = [
    'name',
    'email',
    'password',
    'nationalid',
    'phonenumber',
  ];

  ExcelImport parse(Uint8List bytes) {
    final Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      throw ApiException('Could not read this file. Is it a valid Excel file?');
    }
    if (excel.tables.isEmpty) {
      throw ApiException('The Excel file has no sheets.');
    }

    final sheet = excel.tables[excel.tables.keys.first]!;
    final table = sheet.rows
        .map((row) => row.map((cell) => _cellText(cell?.value)).toList())
        .toList();

    final headerIndex = table.indexWhere((r) => r.any((c) => c.isNotEmpty));
    if (headerIndex < 0) throw ApiException('The sheet is empty.');

    final index = <String, int>{};
    final header = table[headerIndex];
    for (var i = 0; i < header.length; i++) {
      final key = _aliases[_normalize(header[i])];
      if (key != null) index.putIfAbsent(key, () => i);
    }

    final missing = _requiredKeys.where((k) => !index.containsKey(k)).toList();
    if (missing.isNotEmpty) {
      throw ApiException(
        'Missing columns: ${missing.join(', ')}. '
        'Required: ${requiredColumns.join(', ')}.',
      );
    }

    final rows = <ImportRow>[];
    for (var i = headerIndex + 1; i < table.length; i++) {
      final r = table[i];
      if (r.every((c) => c.isEmpty)) continue;
      String get(String key) {
        final col = index[key];
        return (col == null || col >= r.length) ? '' : r[col];
      }

      rows.add(_buildRow(i + 1, get));
    }

    if (rows.isEmpty) {
      throw ApiException('No students found under the header row.');
    }
    return ExcelImport(rows);
  }

  ImportRow _buildRow(int rowNumber, String Function(String) get) {
    final name = get('name');
    final email = get('email');
    final password = get('password');
    final nationalId = get('nationalid');
    final phone = get('phonenumber');
    final errors = <String>[];

    void check(String field, String? error) {
      if (error != null) errors.add('$field: $error');
    }

    check('name', AppValidators.name(name));
    check('email', AppValidators.email(email));
    check('password', AppValidators.strongPassword(password));
    check('national_id', AppValidators.nationalId(nationalId));
    check('phonenumber', AppValidators.phone(phone));

    final roleText = get('role').toLowerCase();
    UserRole role = UserRole.student;
    if (roleText.isNotEmpty) {
      final match = UserRole.values.where((r) => r.name == roleText);
      if (match.isEmpty) {
        errors.add('role: "$roleText" is not a valid role');
      } else {
        role = match.first;
      }
    }

    int? number(String field, String value, int min, int max) {
      if (value.isEmpty) return null;
      final n = int.tryParse(value);
      if (n == null || n < min || n > max) {
        errors.add('$field: must be a number between $min and $max');
        return null;
      }
      return n;
    }

    final day = number('birth_day', get('birthday'), 1, 31);
    final month = number('birth_month', get('birthmonth'), 1, 12);
    final year = number('birth_year', get('birthyear'), 1900, DateTime.now().year);

    if (errors.isNotEmpty) {
      return ImportRow(
        rowNumber: rowNumber,
        name: name,
        email: email,
        phone: phone,
        error: errors.join(' · '),
      );
    }

    final normalizedPhone = AppValidators.normalizePhone(phone);
    return ImportRow(
      rowNumber: rowNumber,
      name: name,
      email: email,
      phone: normalizedPhone,
      request: SignUpRequest(
        name: name,
        email: email,
        password: password,
        nationalId: nationalId,
        phoneNumber: normalizedPhone,
        role: role,
        birthDay: day,
        birthMonth: month,
        birthYear: year,
        address: get('address'),
        gender: get('gender').toLowerCase(),
      ),
    );
  }

  Future<List<ImportResult>> upload(
    List<ImportRow> rows, {
    void Function(int done, int total)? onProgress,
  }) async {
    final results = <ImportResult>[];
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      try {
        await _signUp.signUp(row.request!);
        results.add(
          ImportResult(
            rowNumber: row.rowNumber,
            name: row.name,
            success: true,
            message: 'Created',
          ),
        );
      } on ApiException catch (e) {
        results.add(
          ImportResult(
            rowNumber: row.rowNumber,
            name: row.name,
            success: false,
            message: e.message,
          ),
        );
      } catch (_) {
        results.add(
          ImportResult(
            rowNumber: row.rowNumber,
            name: row.name,
            success: false,
            message: 'Unexpected error',
          ),
        );
      }
      onProgress?.call(i + 1, rows.length);
    }
    return results;
  }

  static String _normalize(String header) =>
      header.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static String _cellText(dynamic cellValue) {
    if (cellValue == null) return '';
    final dynamic raw = (cellValue as dynamic).value;
    if (raw == null) return '';
    if (raw is String) return raw.trim();
    if (raw is TextSpan) return _spanText(raw).trim();
    if (raw is double && raw == raw.truncateToDouble()) {
      return raw.toInt().toString();
    }
    return raw.toString().trim();
  }

  static String _spanText(TextSpan span) {
    final buffer = StringBuffer(span.text ?? '');
    for (final child in span.children ?? const <TextSpan>[]) {
      buffer.write(_spanText(child));
    }
    return buffer.toString();
  }
}
