import 'package:museum_brawijaya/features/auth/data/datasources/auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';
import 'package:museum_brawijaya/features/auth/data/models/registration_request_dto.dart';

/// ============ DATA DUMMY AKUN (sementara, sebelum ada server) ============
/// Email / nomor di bawah dianggap SUDAH TERDAFTAR.
class DummyAuthDataSource implements AuthDataSource {
  /// Kode verifikasi yang dianggap benar (email maupun telepon)
  static const String validCode = '111111';

  static const Set<String> registeredEmails = {
    'admin01@gmail.com', // minimal 6 karakter sebelum @gmail.com
    'museum@gmail.com',
  };

  /// Format: kode negara + nomor (tanpa 0 di depan)
  static const Set<String> registeredPhones = {
    '+6281234567890', // Indonesia
    '+12025550123', // US
  };

  int _seq = 0;

  @override
  Future<bool> isContactRegistered({required bool isPhone, required String contact}) async =>
      isPhone ? registeredPhones.contains(contact) : registeredEmails.contains(contact.toLowerCase());

  @override
  Future<void> sendVerificationCode({required bool isPhone, required String contact}) async {
    // Dummy: tidak ada yang dikirim. Kode yang benar selalu [validCode].
  }

  @override
  Future<bool> verifyCode({required String contact, required String code}) async => code == validCode;

  @override
  Future<AppUserDto> register(RegistrationRequestDto request) async {
    _seq++;
    return AppUserDto(
      id: 'usr_$_seq',
      name: request.name,
      email: request.isPhone ? null : request.contact,
      phone: request.isPhone ? request.contact : null,
    );
  }
}
