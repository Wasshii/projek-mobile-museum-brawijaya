import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';
import 'package:museum_brawijaya/features/auth/data/models/registration_request_dto.dart';

/// Sumber data akun. Repository hanya mengenal class abstrak ini.
///
/// Sekarang: [DummyAuthDataSource] (data contoh).
/// Nanti: `RemoteAuthDataSource` yang memanggil web (dan mengubah JSON <-> DTO).
abstract class AuthDataSource {
  Future<bool> isContactRegistered({required bool isPhone, required String contact});

  Future<void> sendVerificationCode({required bool isPhone, required String contact});

  Future<bool> verifyCode({required String contact, required String code});

  Future<AppUserDto> register(RegistrationRequestDto request);
}
