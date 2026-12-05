import 'package:dio/dio.dart';
import 'package:nexed/core/network/api_constants.dart';
import 'package:nexed/core/network/dio_client.dart';
import 'package:nexed/core/storage/token_storage.dart';
import 'package:nexed/features/auth/data/auth_models.dart';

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
      // Held in memory only, so the /user/me call below is authorised.
      await TokenStorage.save(result.accessToken);

      // The token has no role, so ask the server who we are. Without a
      // role we can't pick the right home screen, so don't stay signed in.
      final role = await _fetchRole() ?? result.user.role;
      if (role == null) {
        await TokenStorage.clear();
        throw ApiException(
          'Signed in, but your account details could not be loaded. '
          'Please try again.',
        );
      }

      if (rememberMe) {
        await TokenStorage.save(result.accessToken, persist: true);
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

  Future<void> logout() => TokenStorage.clear();
}
