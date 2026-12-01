import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';

/// KONTRAK data akun. ViewModel hanya mengenal class abstrak ini.
///
/// Sekarang diimplementasikan oleh `DummyAuthRepository` (data contoh).
/// Saat web/API sudah jadi, buat `ApiAuthRepository implements AuthRepository`
/// lalu ganti satu baris di `app/app_providers.dart`.
abstract class AuthRepository {
  /// Apakah email / nomor ini sudah terdaftar?
  /// [contact] = email (huruf kecil) atau nomor lengkap dengan kode negara.
  Future<bool> isContactRegistered({required bool isPhone, required String contact});

  /// Minta server mengirim kode verifikasi (email / SMS). Juga dipakai untuk "Kirim ulang".
  Future<void> sendVerificationCode({required bool isPhone, required String contact});

  /// true jika [code] benar.
  Future<bool> verifyCode({required String contact, required String code});

  /// Membuat akun baru, mengembalikan akun yang dibuat server.
  Future<AppUser> register(RegistrationRequest request);
}
