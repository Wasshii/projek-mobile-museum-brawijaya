import 'package:museum_brawijaya/features/account/data/datasources/email_change_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/email_change_repository.dart';

/// Implementasi [EmailChangeRepository].
class EmailChangeRepositoryImpl implements EmailChangeRepository {
  EmailChangeRepositoryImpl(this._dataSource);
  final EmailChangeDataSource _dataSource;

  @override
  Future<void> sendOldCode() => _dataSource.sendOldCode();

  @override
  Future<String> verifyOldCode(String code) => _dataSource.verifyOldCode(code);

  @override
  Future<void> sendNewCode({required String changeToken, required String newEmail}) =>
      _dataSource.sendNewCode(changeToken: changeToken, newEmail: newEmail);

  @override
  Future<String> verifyNewCode({required String changeToken, required String newEmail, required String code}) =>
      _dataSource.verifyNewCode(changeToken: changeToken, newEmail: newEmail, code: code);

  @override
  Future<String> confirm(String confirmToken) => _dataSource.confirm(confirmToken);
}
