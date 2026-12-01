import 'package:museum_brawijaya/features/access/data/datasources/access_data_source.dart';
import 'package:museum_brawijaya/features/access/data/datasources/access_grant_store.dart';
import 'package:museum_brawijaya/features/access/domain/repositories/access_repository.dart';

/// Implementasi [AccessRepository]: kode diperiksa [AccessDataSource] (server),
/// status terbuka disimpan di [AccessGrantStore] (HP).
class AccessRepositoryImpl implements AccessRepository {
  AccessRepositoryImpl(this._dataSource, [AccessGrantStore? store]) : _store = store ?? MemoryAccessGrantStore();
  final AccessDataSource _dataSource;
  final AccessGrantStore _store;

  @override
  Future<bool> verifyAccessCode({required String userId, required String code}) =>
      _dataSource.verifyAccessCode(userId: userId, code: code);

  @override
  Future<DateTime?> loadUnlockExpiry(String userId) async => (await _store.load())[userId];

  @override
  Future<void> saveUnlockExpiry(String userId, DateTime expiresAt) async {
    final grants = await _store.load();
    grants[userId] = expiresAt;
    // Catatan akun lain yang sudah lewat tidak perlu disimpan lagi
    grants.removeWhere((_, v) => !v.isAfter(DateTime.now()));
    await _store.save(grants);
  }

  @override
  Future<void> clearUnlock(String userId) async {
    final grants = await _store.load();
    if (grants.remove(userId) != null) await _store.save(grants);
  }
}
