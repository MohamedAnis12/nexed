import '../../../features/auth/data/auth_models.dart';

/// Local key-value storage.
///
/// Reads are synchronous. Writes return a [Future] that completes once the
/// value is persisted to disk; callers should `await` it before relying on
/// the data surviving an app restart (e.g. before navigating after login).
abstract class IStorageService {
  Future<void> initialize();

  AuthUser? getUser();
  Future<void> setUser(AuthUser user);
  Future<void> removeUser();

  String? getId();
  Future<void> setId(String id);
  Future<void> removeId();
}
