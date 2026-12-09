import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../../features/auth/data/auth_models.dart';
import 'i_storage_service.dart';

/// Hive-backed local storage.
///
/// Hive updates its in-memory box synchronously, so reads right after a write
/// already see the new value; the returned futures complete when the change
/// is flushed to disk.
class StorageService implements IStorageService {
  StorageService._privateConstructor();
  static final StorageService instance = StorageService._privateConstructor();

  static const String boxKey = "BoxKey";
  static const String userKey = "UserKey";
  static const String idKey = "IdKey";

  Box<dynamic> get _box => Hive.box<dynamic>(boxKey);

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox<dynamic>(boxKey);
  }

  @override
  Future<void> setId(String id) => _box.put(idKey, id);

  @override
  String? getId() {
    final id = _box.get(idKey);
    return id is String ? id : null;
  }

  @override
  Future<void> removeId() => _box.delete(idKey);

  @override
  Future<void> setUser(AuthUser user) => _box.put(userKey, user.toJson());

  @override
  AuthUser? getUser() {
    final user = _box.get(userKey);
    return user is Map ? AuthUser.fromJson(Map<String, dynamic>.from(user)) : null;
  }

  @override
  Future<void> removeUser() => _box.delete(userKey);
}
