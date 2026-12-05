import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';

/// One row of the server's import report.
class BulkRow {
  BulkRow({
    required this.sheet,
    required this.row,
    required this.name,
    required this.email,
    this.role,
    this.message,
  });

  factory BulkRow.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? json['user'] as Map : const {};
    return BulkRow(
      sheet: json['sheet']?.toString() ?? '',
      row: (json['row'] as num?)?.toInt() ?? 0,
      name: user['name']?.toString() ?? '',
      email: user['email']?.toString() ?? '',
      role: user['role']?.toString(),
      message: json['message']?.toString(),
    );
  }

  final String sheet;
  final int row;
  final String name;
  final String email;
  final String? role;

  /// Why the row was rejected (problem rows only).
  final String? message;
}

/// The server's report after importing a template.
class BulkUploadReport {
  BulkUploadReport({
    required this.sheetsProcessed,
    required this.totalRows,
    required this.added,
    required this.problems,
  });

  factory BulkUploadReport.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map ? json['summary'] as Map : const {};
    List<BulkRow> rows(String key) => [
      for (final r in json[key] is List ? json[key] as List : const [])
        if (r is Map<String, dynamic>) BulkRow.fromJson(r),
    ];
    final added = rows('successfullyAddedUsers');
    final problems = rows('problematicRows');
    return BulkUploadReport(
      sheetsProcessed: (summary['sheetsProcessed'] as num?)?.toInt() ?? 0,
      totalRows:
          (summary['totalRows'] as num?)?.toInt() ??
          added.length + problems.length,
      added: added,
      problems: problems,
    );
  }

  final int sheetsProcessed;
  final int totalRows;
  final List<BulkRow> added;
  final List<BulkRow> problems;
}

/// Bulk user registration through the server's Excel template.
class BulkUploadService {
  BulkUploadService({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  static const templateFileName = 'users_template.xlsx';
  static const _xlsxType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  /// Public link to the template, for opening in a browser.
  static Uri get templateUrl =>
      Uri.parse(ApiConstants.baseUrl + ApiConstants.bulkTemplate);

  Future<Uint8List> downloadTemplate() async {
    try {
      final response = await _dio.get<List<int>>(
        ApiConstants.bulkTemplate,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Sends a filled-in template; the server creates the accounts and
  /// reports every row that failed.
  Future<BulkUploadReport> upload(Uint8List bytes, String fileName) async {
    try {
      final response = await _dio.post(
        ApiConstants.bulkUpload,
        data: FormData.fromMap({
          'bulk_upload_template': MultipartFile.fromBytes(
            bytes,
            filename: fileName,
            contentType: DioMediaType.parse(_xlsxType),
          ),
        }),
        // Large sheets take a while: the server creates one account per row.
        options: Options(receiveTimeout: const Duration(minutes: 3)),
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw ApiException('Unexpected response from server.');
      }
      return BulkUploadReport.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
