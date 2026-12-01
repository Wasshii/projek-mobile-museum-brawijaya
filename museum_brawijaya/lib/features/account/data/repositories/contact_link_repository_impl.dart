import 'package:museum_brawijaya/features/account/data/datasources/contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/contact_link_repository.dart';

/// Implementasi [ContactLinkRepository]: meneruskan ke [ContactLinkDataSource].
/// Tidak tahu apakah sumbernya dummy atau backend.
class ContactLinkRepositoryImpl implements ContactLinkRepository {
  ContactLinkRepositoryImpl(this._dataSource);
  final ContactLinkDataSource _dataSource;

  @override
  Future<void> sendCode({required bool isPhone, required String contact}) =>
      _dataSource.sendCode(isPhone: isPhone, contact: contact);

  @override
  Future<String> confirm({required bool isPhone, required String contact, required String code}) =>
      _dataSource.confirm(isPhone: isPhone, contact: contact, code: code);
}
