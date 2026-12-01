import 'package:museum_brawijaya/features/account/data/datasources/account_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/entities/account_security.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/account_security_repository.dart';

/// Implementasi [AccountSecurityRepository]: meneruskan ke [AccountDataSource].
class AccountSecurityRepositoryImpl implements AccountSecurityRepository {
  AccountSecurityRepositoryImpl(this._dataSource);
  final AccountDataSource _dataSource;

  @override
  Future<AccountSecurity> getSecurity() => _dataSource.fetchSecurity();

  @override
  Future<bool> setTwoStep(bool enabled) => _dataSource.setTwoStep(enabled);
}
