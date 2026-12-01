/// Aturan validasi form akun. Fungsi murni (tanpa UI, tanpa jaringan),
/// jadi mudah dites. Hasilnya berupa KUNCI terjemahan error, atau null jika valid.
///
/// Catatan: aturan yang butuh server (email sudah terdaftar, kode salah)
/// TIDAK ada di sini, itu dijawab oleh AuthRepository.
class AuthValidators {
  AuthValidators._();

  static const int minNameLength = 10;
  static const int maxNameLength = 50;
  static const int minPasswordLength = 10;
  static const int maxPasswordLength = 50;
  static const int minPhoneLength = 8;
  static const int maxPhoneLength = 13;
  static const int verificationCodeLength = 6;

  // Email hanya valid jika:
  //  - berakhiran @gmail.com dan SEMUA huruf kecil
  //  - minimal 6 karakter sebelum @gmail.com  -> {6,}  (ubah angka 6 untuk batas lain)
  static final RegExp _emailRegex = RegExp(r'^[a-z0-9._%+\-]{6,}@gmail\.com$');

  static String? nameError(String value) {
    final t = value.trim();
    if (t.isEmpty) return 'name_empty';
    if (t.length < minNameLength) return 'name_short';
    return null;
  }

  /// Menghapus angka 0 di depan nomor telepon ("0812..." -> "812...").
  static String cleanPhone(String raw) => raw.replaceFirst(RegExp(r'^0+'), '');

  /// Cek FORMAT email / telepon saja.
  static String? contactFormatError({required bool isPhone, required String email, required String phone}) {
    if (isPhone) {
      if (phone.isEmpty) return 'phone_empty';
      final p = cleanPhone(phone);
      if (p.length < minPhoneLength || p.length > maxPhoneLength) return 'phone_invalid';
      return null;
    }
    if (!_emailRegex.hasMatch(email.trim())) return 'email_invalid'; // kosong & typo -> pesan sama
    return null;
  }

  // ---------- Menautkan email / nomor telepon ke akun (Profil > Keamanan) ----------
  static const int minLinkPhoneDigits = 10;
  static const int maxLinkPhoneDigits = 13;

  /// [raw] = angka yang diketik pengguna (termasuk 0 di depan).
  static String? linkPhoneError(String raw) {
    if (raw.isEmpty) return 'link_phone_empty'; // "Masukkan Nomor Telepon Anda"
    if (raw.length < minLinkPhoneDigits || raw.length > maxLinkPhoneDigits) return 'link_phone_range'; // "Minimal 10-13 Digit"
    return null;
  }

  static String? linkEmailError(String email) {
    if (email.trim().isEmpty) return 'link_email_empty'; // "Masukkan Email Anda"
    return contactFormatError(isPhone: false, email: email, phone: '');
  }

  static String? codeError(String code) => code.trim().isEmpty ? 'code_empty' : null;

  static String? passwordError(String value) {
    if (value.isEmpty) return 'pw_empty';
    if (value.length < minPasswordLength) return 'name_short'; // "minimal 10 - 15 karakter"
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(value);
    final hasNumber = RegExp(r'\d').hasMatch(value);
    final hasSymbol = RegExp(r'[^\p{L}\p{N}\s]', unicode: true).hasMatch(value);
    if (!(hasLetter && hasNumber && hasSymbol)) return 'pw_weak';
    return null;
  }
}
