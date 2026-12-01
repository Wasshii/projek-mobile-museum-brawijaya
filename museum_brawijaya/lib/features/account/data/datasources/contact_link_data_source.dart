/// Sumber data penautan kontak. Repository hanya mengenal class abstrak ini.
/// Aturan yang gagal dilempar sebagai `ContactLinkException` (lihat domain/entities).
abstract class ContactLinkDataSource {
  Future<void> sendCode({required bool isPhone, required String contact});

  /// Mengembalikan kontak yang tersimpan di akun.
  Future<String> confirm({required bool isPhone, required String contact, required String code});
}
