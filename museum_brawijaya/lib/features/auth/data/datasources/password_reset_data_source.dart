import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';

/// Sumber data lupa password. Kegagalan dilempar sebagai [ApiException].
abstract class PasswordResetDataSource {
  Future<void> sendCode(String email);
  Future<String> verifyCode({required String email, required String code});
  Future<AppUserDto> resetPassword({required String resetToken, required String password});
}

class RemotePasswordResetDataSource implements PasswordResetDataSource {
  RemotePasswordResetDataSource(this._api);
  final ApiClient _api;

  @override
  Future<void> sendCode(String email) async {
    await _api.post('/api/mobile/auth/forgot/send-code', body: {'email': email});
  }

  @override
  Future<String> verifyCode({required String email, required String code}) async {
    final res = await _api.post('/api/mobile/auth/forgot/verify', body: {'email': email, 'code': code});
    return res['reset_token'] as String;
  }

  @override
  Future<AppUserDto> resetPassword({required String resetToken, required String password}) async {
    final res = await _api.post('/api/mobile/auth/forgot/reset', body: {'reset_token': resetToken, 'password': password});
    _api.authToken = res['token'] as String?; // akun langsung masuk
    return AppUserDto.fromJson(res['user'] as Map<String, dynamic>);
  }
}

/// Mode dummy / tes: kode benar 111111, kode 000000 dianggap kedaluwarsa, email "tidakada@gmail.com" belum terdaftar.
class DummyPasswordResetDataSource implements PasswordResetDataSource {
  static const String validCode = '111111';
  static const String expiredCode = '000000';
  static const String unknownEmail = 'tidakada@gmail.com';

  @override
  Future<void> sendCode(String email) async {
    if (email == unknownEmail) throw const ApiException(statusCode: 404, message: 'Email belum terdaftar', code: 'email_not_found');
  }

  @override
  Future<String> verifyCode({required String email, required String code}) async {
    if (code == expiredCode) throw const ApiException(statusCode: 400, message: 'Kode kedaluwarsa', code: 'code_expired');
    if (code != validCode) throw const ApiException(statusCode: 400, message: 'Kode tidak valid', code: 'code_invalid');
    return 'dummy-reset-token';
  }

  @override
  Future<AppUserDto> resetPassword({required String resetToken, required String password}) async =>
      const AppUserDto(id: 'usr_dummy', name: 'Dummy User', email: 'dummy@gmail.com');
}
