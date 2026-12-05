import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds the signed-in user's token and role.
///
/// The token always lives in memory for the current run. It is also written
/// to secure storage only when the user ticks "Remember me", so the next
/// launch can skip the login screen.
class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _tokenKey = 'access_token';
  static const String _roleKey = 'user_role';

  static String? _token;

  /// Keeps [token] for this session; with [persist], across restarts too.
  static Future<void> save(String token, {bool persist = false}) async {
    _token = token;
    if (persist) {
      await _storage.write(key: _tokenKey, value: token);
    } else {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _roleKey);
    }
  }

  /// Saves the role next to a remembered token, so the app knows which home
  /// screen to open on launch. Does nothing for a session-only login.
  static Future<void> saveRole(String role) async {
    if (await _storage.read(key: _tokenKey) == null) return;
    await _storage.write(key: _roleKey, value: role);
  }

  static Future<String?> read() async =>
      _token ??= await _storage.read(key: _tokenKey);

  static Future<String?> readRole() => _storage.read(key: _roleKey);

  static Future<void> clear() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
  }
}
