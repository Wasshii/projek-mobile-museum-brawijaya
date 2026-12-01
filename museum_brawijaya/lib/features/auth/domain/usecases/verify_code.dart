import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';

/// ATURAN BISNIS pendaftaran langkah 3: kode tidak boleh kosong dan harus benar.
/// Mengembalikan kunci teks error, atau null jika kode benar.
class VerifyCode {
  VerifyCode(this._repository);
  final AuthRepository _repository;

  Future<String?> call({required String contact, required String code}) async {
    final formatError = AuthValidators.codeError(code);
    if (formatError != null) return formatError;
    final ok = await _repository.verifyCode(contact: contact, code: code.trim());
    return ok ? null : 'code_invalid';
  }
}
