import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds the signed-in user's tokens and role.
///
/// The access token lasts 15 minutes; the refresh token (30 days) gets a new
/// one from `/user/refresh`. Both always live in memory for the current run,
/// and are also written to secure storage only when the user ticked
/// "Remember me", so the next launch can skip the login screen.
///
/// On web the refresh token is an httpOnly cookie the browser keeps itself,
/// so [refreshToken] stays null there.
class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';
  static const String _roleKey = 'user_role';

  static String? _access;
  static String? _refresh;
  static bool _remembered = false;
  static bool _loaded = false;

  /// Starts a session. With [remember], it also survives app restarts.
  static Future<void> startSession({
    required String accessToken,
    String? refreshToken,
    bool remember = false,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
    _remembered = remember;
    _loaded = true;
    if (remember) {
      await _storage.write(key: _accessKey, value: accessToken);
      await _write(_refreshKey, refreshToken);
    } else {
      await _deleteAll();
    }
  }

  /// Replaces the access token after a refresh, keeping the session's
  /// remembered or session-only status.
  static Future<void> updateAccessToken(String accessToken) async {
    _access = accessToken;
    if (_remembered) await _storage.write(key: _accessKey, value: accessToken);
  }

  /// Saves the role next to a remembered session, so the app knows which
  /// home screen to open on launch.
  static Future<void> saveRole(String role) async {
    if (_remembered) await _storage.write(key: _roleKey, value: role);
  }

  static Future<String?> read() async {
    await _load();
    return _access;
  }

  static Future<String?> readRefreshToken() async {
    await _load();
    return _refresh;
  }

  static Future<String?> readRole() => _storage.read(key: _roleKey);

  static Future<void> clear() async {
    _access = null;
    _refresh = null;
    _remembered = false;
    _loaded = true;
    await _deleteAll();
  }

  /// Loads a remembered session from storage once per run.
  static Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;
    _access = await _storage.read(key: _accessKey);
    _refresh = await _storage.read(key: _refreshKey);
    _remembered = _access != null;
  }

  static Future<void> _write(String key, String? value) => value == null
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);

  static Future<void> _deleteAll() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _roleKey);
  }

  /// Forgets everything held in memory. Tests only.
  static void resetForTest() {
    _access = null;
    _refresh = null;
    _remembered = false;
    _loaded = false;
  }
}
