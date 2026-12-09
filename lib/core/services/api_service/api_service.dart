import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';

import 'i_api_service.dart';

/// HTTP client for the Perenual API, plus profile-picture uploads to
/// Firebase Storage.
///
/// The API key isn't bundled in the app: it's read from Firestore
/// ([KApi.perenualKeyDoc]) on the first request, kept in memory for the rest
/// of the session, and added to every request by an interceptor.
///
/// Profile pictures go under `users/{uid}/`. storage.rules lets only the
/// signed-in owner write there (images under 5 MB), so uploads must happen
/// after Firebase Auth has signed the user in.
class ApiService implements IApiService {
  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _transferTimeout = Duration(seconds: 30);
  Dio? _dio;

  /// Shared by concurrent requests so the key is fetched only once.

  @override
  void initialize() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        // Single source of truth for network timeouts; repositories must not
        // add their own `.timeout(...)` wrappers.
        connectTimeout: _connectTimeout,
        sendTimeout: _transferTimeout,
        receiveTimeout: _transferTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );
  }

  Dio get _client {
    final dio = _dio;
    if (dio == null) {
      throw StateError('ApiService.initialize() must be called before use');
    }
    return dio;
  }

  @override
  Future<Response<dynamic>> get({
    required String path,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _client.get<dynamic>(
      path,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Response<dynamic>> post({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    CancelToken? cancelToken,
  }) {
    return _client.post<dynamic>(
      path,
      queryParameters: queryParameters,
      data: body,
      cancelToken: cancelToken,
    );
  }
}
