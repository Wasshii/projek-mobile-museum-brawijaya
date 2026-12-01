import 'package:museum_brawijaya/features/access/domain/repositories/access_repository.dart';

/// ATURAN BISNIS kode akses: kode tidak boleh kosong; sisanya dinilai repository (server).
class VerifyAccessCode {
  VerifyAccessCode(this._repository);
  final AccessRepository _repository;

  Future<bool> call({required String userId, required String code}) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;
    return _repository.verifyAccessCode(userId: userId, code: trimmed);
  }
}
