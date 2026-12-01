/// Sumber data kode akses. Sekarang: [DummyAccessDataSource]. Nanti: `RemoteAccessDataSource`
/// (server yang menentukan kode valid & masa berlakunya).
abstract class AccessDataSource {
  Future<bool> verifyAccessCode({required String userId, required String code});
}
