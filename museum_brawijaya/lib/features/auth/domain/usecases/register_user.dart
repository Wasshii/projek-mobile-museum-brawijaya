import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';

/// Hasil [RegisterUser]: akun yang dibuat, atau kunci teks error.
class RegisterResult {
  const RegisterResult.success(AppUser this.user) : errorKey = null;
  const RegisterResult.error(String key)
      : errorKey = key,
        user = null;

  final AppUser? user;
  final String? errorKey;

  bool get isSuccess => user != null;
}

/// ATURAN BISNIS pendaftaran langkah 4: password harus kuat, lalu akun dibuat.
class RegisterUser {
  RegisterUser(this._repository);
  final AuthRepository _repository;

  Future<RegisterResult> call(RegistrationRequest request) async {
    final formatError = AuthValidators.passwordError(request.password);
    if (formatError != null) return RegisterResult.error(formatError);
    final user = await _repository.register(request);
    return RegisterResult.success(user);
  }
}
