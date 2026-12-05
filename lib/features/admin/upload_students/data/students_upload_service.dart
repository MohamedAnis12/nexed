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
    'birth_date',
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
    'birthdate': 'birthdate',
    'dateofbirth': 'birthdate',
    'dob': 'birthdate',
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
    final List<List<String>> table;
    try {
      table = sheet.rows
          .map((row) => row.map((cell) => _cellText(cell?.value)).toList())
          .toList();
    } catch (_) {
      throw ApiException('Some cells in this file could not be read.');
    }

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

    _markDuplicates(rows);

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

    // Formulas are stored without their result, so their value is unknown.
    for (final key in _requiredKeys) {
      if (get(key).startsWith('=')) {
        errors.add('$key: formulas are not supported, paste values instead');
      }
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

    var day = number('birth_day', get('birthday'), 1, 31);
    var month = number('birth_month', get('birthmonth'), 1, 12);
    var year = number(
      'birth_year',
      get('birthyear'),
      1900,
      DateTime.now().year,
    );

    // A single birth_date column (a real Excel date, or text like
    // 2004-05-21 or 21/5/2004) fills in whichever parts are missing.
    final birthDateText = get('birthdate');
    if (birthDateText.isNotEmpty) {
      final date = _parseDate(birthDateText);
      if (date == null || date.year < 1900 || date.isAfter(DateTime.now())) {
        errors.add('birth_date: "$birthDateText" is not a valid date');
      } else {
        day ??= date.day;
        month ??= date.month;
        year ??= date.year;
      }
    }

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

  /// Marks rows whose email or national ID already appeared in an earlier
  /// row of the same file, so the same person is not submitted twice.
  static void _markDuplicates(List<ImportRow> rows) {
    final emails = <String, int>{};
    final ids = <String, int>{};
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      final request = row.request;
      if (request == null) continue;
      final email = request.email.trim().toLowerCase();
      final id = request.nationalId.trim();
      final errors = <String>[
        if (emails.containsKey(email)) 'email: same as row ${emails[email]}',
        if (ids.containsKey(id)) 'national_id: same as row ${ids[id]}',
      ];
      if (errors.isNotEmpty) {
        rows[i] = ImportRow(
          rowNumber: row.rowNumber,
          name: row.name,
          email: row.email,
          phone: row.phone,
          error: errors.join(' · '),
        );
        continue;
      }
      emails[email] = row.rowNumber;
      ids[id] = row.rowNumber;
    }
  }

  /// Accepts yyyy-mm-dd (what date cells are turned into) or d/m/yyyy.
  static DateTime? _parseDate(String text) {
    final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(text);
    final dmy = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$')
        .firstMatch(text);
    int y, m, d;
    if (iso != null) {
      y = int.parse(iso[1]!);
      m = int.parse(iso[2]!);
      d = int.parse(iso[3]!);
    } else if (dmy != null) {
      d = int.parse(dmy[1]!);
      m = int.parse(dmy[2]!);
      y = int.parse(dmy[3]!);
    } else {
      return null;
    }
    final date = DateTime(y, m, d);
    // DateTime rolls 31/2 over into March; reject that instead.
    if (date.year != y || date.month != m || date.day != d) return null;
    return date;
  }

  static String _normalize(String header) =>
      header.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static String _cellText(CellValue? cell) {
    String two(int n) => n.toString().padLeft(2, '0');
    return switch (cell) {
      null => '',
      TextCellValue(:final value) => _spanText(value).trim(),
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) =>
        value == value.truncateToDouble()
            ? value.toInt().toString()
            : value.toString(),
      BoolCellValue(:final value) => value.toString(),
      DateCellValue(:final year, :final month, :final day) =>
        '$year-${two(month)}-${two(day)}',
      DateTimeCellValue(:final year, :final month, :final day) =>
        '$year-${two(month)}-${two(day)}',
      TimeCellValue(:final hour, :final minute) =>
        '${two(hour)}:${two(minute)}',
      FormulaCellValue(:final formula) =>
        formula.startsWith('=') ? formula : '=$formula',
    };
  }

  static String _spanText(TextSpan span) {
    final buffer = StringBuffer(span.text ?? '');
    for (final child in span.children ?? const <TextSpan>[]) {
      buffer.write(_spanText(child));
    }
    return buffer.toString();
  }
}
