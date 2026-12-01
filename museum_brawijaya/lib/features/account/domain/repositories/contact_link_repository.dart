/// KONTRAK menautkan email / nomor telepon kedua ke akun yang sedang masuk.
/// Akun yang daftar dengan email menautkan nomor telepon, dan sebaliknya.
///
/// Kegagalan aturan (kontak sudah dipakai, kode salah / kedaluwarsa) dilempar sebagai
/// `ContactLinkException`; masalah jaringan dilempar sebagai `ApiException`.
abstract class ContactLinkRepository {
  /// Minta server mengirim kode verifikasi ke [contact]. Juga dipakai untuk "Kirim ulang".
  /// [contact] = email (huruf kecil) atau nomor lengkap dengan kode negara.
  Future<void> sendCode({required bool isPhone, required String contact});

  /// Cek [code]. Bila benar, kontak tersimpan di akun dan dikembalikan.
  Future<String> confirm({required bool isPhone, required String contact, required String code});
}
