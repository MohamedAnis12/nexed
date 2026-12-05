import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
        // A 401 on any request but login means the saved session is no
        // longer valid, not that the password was wrong.
        if (code == 401 && !_isLogin(e.requestOptions)) {
          return ApiException(sessionExpiredMessage, statusCode: code);
        }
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

  static const sessionExpiredMessage =
      'Your session has expired. Please sign in again.';

  static bool _isLogin(RequestOptions options) =>
      ApiConstants.authPaths.contains(options.path);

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
  DioClient._({HttpClientAdapter? adapter})
    : dio = Dio(_options()),
      _refreshDio = Dio(_options()) {
    if (adapter != null) {
      dio.httpClientAdapter = adapter;
      _refreshDio.httpClientAdapter = adapter;
    }
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.read();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          final options = e.requestOptions;
          final expired =
              e.response?.statusCode == 401 &&
              !ApiConstants.authPaths.contains(options.path);
          if (!expired) return handler.next(e);

          // The 15-minute access token ran out: get a new one with the
          // refresh token and send the request again, once.
          if (options.extra[_retriedKey] != true &&
              await refreshAccessToken()) {
            try {
              options.extra[_retriedKey] = true;
              options.headers['Authorization'] =
                  'Bearer ${await TokenStorage.read()}';
              return handler.resolve(await dio.fetch(options));
            } on DioException catch (retryError) {
              return handler.next(retryError);
            }
          }

          await TokenStorage.clear();
          onSessionExpired?.call();
          handler.next(e);
        },
      ),
    );
  }

  /// A client for tests, talking to a fake server through [adapter].
  @visibleForTesting
  factory DioClient.test(HttpClientAdapter adapter) =>
      DioClient._(adapter: adapter);

  static final DioClient instance = DioClient._();

  /// Called after a request is rejected because the session has expired and
  /// could not be refreshed. The app sends the user back to login.
  static void Function()? onSessionExpired;

  static const _retriedKey = 'nexed_retried';

  final Dio dio;

  /// Has no interceptors, so a failing refresh can't trigger another one.
  final Dio _refreshDio;

  Future<bool>? _refreshing;

  static BaseOptions _options() => BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
    // On web, lets the browser send and store the httpOnly refresh_token
    // cookie. Ignored on Android and iOS.
    extra: {'withCredentials': true},
  );

  /// Headers that carry the refresh token on Android and iOS, where Dio does
  /// not keep cookies. On web the browser attaches the cookie itself.
  static Future<Map<String, String>> refreshCookieHeader() async {
    if (kIsWeb) return const {};
    final refresh = await TokenStorage.readRefreshToken();
    return refresh == null ? const {} : {'Cookie': 'refresh_token=$refresh'};
  }

  /// Gets a new access token from `/user/refresh`. Concurrent callers share
  /// one request. Returns false when the session can't be renewed.
  Future<bool> refreshAccessToken() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final headers = await refreshCookieHeader();
    if (!kIsWeb && headers.isEmpty) return false;
    try {
      final response = await _refreshDio.post(
        ApiConstants.refresh,
        options: Options(headers: headers),
      );
      final token = response.data is Map
          ? response.data['access_token']?.toString()
          : null;
      if (token == null || token.isEmpty) return false;
      await TokenStorage.updateAccessToken(token);
      return true;
    } on DioException {
      return false;
    }
  }

  /// Reads the refresh token from a login response's `Set-Cookie` headers.
  static String? refreshTokenFrom(Headers headers) {
    for (final cookie in headers.map['set-cookie'] ?? const <String>[]) {
      final match = RegExp(r'(?:^|;\s*)refresh_token=([^;]+)')
          .firstMatch(cookie);
      if (match != null) return match.group(1);
    }
    return null;
  }
}
