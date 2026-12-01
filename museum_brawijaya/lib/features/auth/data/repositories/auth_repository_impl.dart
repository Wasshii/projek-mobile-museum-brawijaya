import 'package:museum_brawijaya/features/auth/data/datasources/auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/models/registration_request_dto.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';

/// Implementasi [AuthRepository]: mengambil data dari [AuthDataSource] lalu
/// mengubah DTO menjadi entity domain. Tidak tahu apakah sumbernya dummy atau web.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);
  final AuthDataSource _dataSource;

  @override
  Future<bool> isContactRegistered({required bool isPhone, required String contact}) =>
      _dataSource.isContactRegistered(isPhone: isPhone, contact: contact);

  @override
  Future<void> sendVerificationCode({required bool isPhone, required String contact}) =>
      _dataSource.sendVerificationCode(isPhone: isPhone, contact: contact);

  @override
  Future<bool> verifyCode({required String contact, required String code}) =>
      _dataSource.verifyCode(contact: contact, code: code);

  @override
  Future<AppUser> register(RegistrationRequest request) async {
    final dto = await _dataSource.register(RegistrationRequestDto.fromEntity(request));
    return dto.toEntity();
  }
}
