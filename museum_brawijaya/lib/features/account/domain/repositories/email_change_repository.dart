/// KONTRAK ganti email penautan (Profil > Detail Data Akun > Ganti Penautan).
///
/// Lima langkah, semuanya diperiksa ulang oleh server (langkah tidak bisa dilewati):
/// (1) kode ke email LAMA, (2) cek kode -> token, (3) email baru + kode ke email BARU,
/// (4) cek kode -> token konfirmasi, (5) konfirmasi -> email di database diganti.
/// Penolakan aturan dilempar sebagai `ContactLinkException(errorKey)`; masalah jaringan sebagai `ApiException`.
abstract class EmailChangeRepository {
  /// Langkah 1: kirim kode ke email akun saat ini.
  Future<void> sendOldCode();

  /// Langkah 2: cek kode email lama. Mengembalikan token untuk langkah berikutnya.
  Future<String> verifyOldCode(String code);

  /// Langkah 3: kirim kode ke [newEmail] (harus beda dari email lama dan belum dipakai akun lain).
  Future<void> sendNewCode({required String changeToken, required String newEmail});

  /// Langkah 4: cek kode email baru. Mengembalikan token konfirmasi.
  Future<String> verifyNewCode({required String changeToken, required String newEmail, required String code});

  /// Langkah 5: ganti email di database. Mengembalikan email yang tersimpan.
  Future<String> confirm(String confirmToken);
}
