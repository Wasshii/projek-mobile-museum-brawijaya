import 'package:museum_brawijaya/features/auth/data/datasources/password_reset_data_source.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/password_reset_repository.dart';

/// Implementasi [PasswordResetRepository]: meneruskan ke [PasswordResetDataSource].
class PasswordResetRepositoryImpl implements PasswordResetRepository {
  PasswordResetRepositoryImpl(this._dataSource);
  final PasswordResetDataSource _dataSource;

  @override
  Future<void> sendCode(String email) => _dataSource.sendCode(email);

  @override
  Future<String> verifyCode({required String email, required String code}) => _dataSource.verifyCode(email: email, code: code);

  @override
  Future<AppUser> resetPassword({required String resetToken, required String password}) async =>
      (await _dataSource.resetPassword(resetToken: resetToken, password: password)).toEntity();
}
