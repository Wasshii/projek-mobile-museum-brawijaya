import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';

/// KONTRAK lupa password: kode ke email -> cek kode -> password baru (langsung masuk).
/// Kegagalan dilempar sebagai `ApiException` (kode: email_not_found, code_invalid, code_expired, reset_expired).
abstract class PasswordResetRepository {
  /// Kirim kode ke [email]. Juga dipakai untuk "Kirim ulang" (kode lama otomatis kedaluwarsa).
  Future<void> sendCode(String email);

  /// Cek kode; bila benar mengembalikan token singkat untuk mengganti password.
  Future<String> verifyCode({required String email, required String code});

  /// Mengganti password di server dan langsung memasukkan akun (email sudah terbukti milik pengguna).
  Future<AppUser> resetPassword({required String resetToken, required String password});
}
