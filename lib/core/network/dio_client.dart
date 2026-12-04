import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/storage/token_storage.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return ApiException('No internet connection.');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        return ApiException(
          _messageFromBody(e.response?.data) ?? _defaultForStatus(code),
          statusCode: code,
        );
      case DioExceptionType.cancel:
        return ApiException('Request was cancelled.');
      default:
        return ApiException('Something went wrong. Please try again.');
    }
  }

  static String? _messageFromBody(dynamic data) {
    if (data is Map) {
      final msg = data['message'] ?? data['error'] ?? data['msg'];
      if (msg is String && msg.trim().isNotEmpty) return msg;
    }
    if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data;
    }
    return null;
  }

  static String _defaultForStatus(int? code) {
    switch (code) {
      case 400:
        return 'Invalid request. Please check your data.';
      case 401:
        return 'Wrong email or password.';
      case 403:
        return 'You do not have permission to do this.';
      case 404:
        return 'Service not found.';
      case 413:
        return 'The file is too large.';
      default:
        return 'Server error${code != null ? ' ($code)' : ''}. Please try again.';
    }
  }

  @override
  String toString() => message;
}

class DioClient {
  DioClient._() : dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 60),
            receiveTimeout: const Duration(seconds: 30),
            headers: {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.read();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._();

  final Dio dio;
}
