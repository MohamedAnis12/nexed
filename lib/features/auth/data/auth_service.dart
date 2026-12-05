import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/features/auth/data/auth_models.dart';
import 'package:nexed/features/auth/data/sign_up_service.dart';

class AuthService {
  AuthService({Dio? dio}) : _dio = dio ?? DioClient.instance.dio;

  final Dio _dio;

  Future<LoginResponse> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {'email': email.trim(), 'password': password},
      );

      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw ApiException('Unexpected response from server.');
      }

      final result = LoginResponse.fromJson(body);
      // On Android/iOS the refresh token arrives as a Set-Cookie header that
      // we keep ourselves; on web the browser keeps the cookie.
      final refreshToken = DioClient.refreshTokenFrom(response.headers);
      // Held in memory only, so the /user/me call below is authorised.
      await TokenStorage.startSession(
        accessToken: result.accessToken,
        refreshToken: refreshToken,
      );

      // The token has no role, so ask the server who we are. Without a
      // role we can't pick the right home screen, so don't stay signed in.
      final rawRole = await _fetchRole() ?? result.user.role;
      if (rawRole == null) {
        await TokenStorage.clear();
        throw ApiException(
          'Signed in, but your account details could not be loaded. '
          'Please try again.',
        );
      }
      final role = UserRole.tryParse(rawRole)?.name;
      if (role == null) {
        await TokenStorage.clear();
        throw ApiException(
          'Your account role "$rawRole" is not supported in this app yet.',
        );
      }

      if (rememberMe) {
        await TokenStorage.startSession(
          accessToken: result.accessToken,
          refreshToken: refreshToken,
          remember: true,
        );
        await TokenStorage.saveRole(role);
      }
      return LoginResponse(
        accessToken: result.accessToken,
        user: AuthUser(
          id: result.user.id,
          name: result.user.name,
          email: result.user.email,
          role: role,
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on FormatException {
      throw ApiException('Unexpected response from server.');
    } catch (_) {
      // Never leave a half-finished login behind.
      await TokenStorage.clear();
      rethrow;
    }
  }

  Future<String?> _fetchRole() async {
    try {
      final response = await _dio.get(ApiConstants.me);
      return _findRole(response.data);
    } on DioException {
      return null;
    }
  }

  String? _findRole(dynamic data, [int depth = 0]) {
    if (data is Map) {
      final role = data['role'];
      if (role is String && role.isNotEmpty) return role.toLowerCase();
      if (depth < 3) {
        for (final value in data.values) {
          final found = _findRole(value, depth + 1);
          if (found != null) return found;
        }
      }
    }
    return null;
  }

  /// Ends the session on the server (clears the refresh cookie) and on the
  /// device. Signs out locally even when the server can't be reached.
  Future<void> logout() async {
    try {
      await _dio.post(
        ApiConstants.logout,
        options: Options(headers: await DioClient.refreshCookieHeader()),
      );
    } on DioException {
      // Offline or already signed out: nothing more to do on the server.
    } finally {
      await TokenStorage.clear();
    }
  }
}
