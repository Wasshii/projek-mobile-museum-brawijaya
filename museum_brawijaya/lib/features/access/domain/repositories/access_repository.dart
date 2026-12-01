/// KONTRAK kode akses.
///
/// Kode diperiksa SERVER (kode valid & masa berlakunya). Setelah kode benar, akun "terbuka" sampai
/// kode itu kedaluwarsa; status terbuka disimpan di HP supaya tetap berlaku walau aplikasi ditutup,
/// HP dimatikan, atau server dimatikan, dan tidak perlu memasukkan kode lagi sampai kedaluwarsa.
abstract class AccessRepository {
  /// true jika [code] milik tiket [userId] yang dibeli HARI INI.
  Future<bool> verifyAccessCode({required String userId, required String code});

  /// Kapan akses [userId] berakhir; null bila belum / tidak pernah terbuka di HP ini.
  Future<DateTime?> loadUnlockExpiry(String userId);

  /// Mencatat bahwa [userId] sudah terbuka sampai [expiresAt].
  Future<void> saveUnlockExpiry(String userId, DateTime expiresAt);

  /// Menghapus catatan terbuka [userId] (kedaluwarsa / akun dihapus).
  Future<void> clearUnlock(String userId);
}
