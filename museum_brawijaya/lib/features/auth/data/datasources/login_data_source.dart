import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';

/// Hasil langkah 1 login. [requiresCode] true = Verifikasi Dua Langkah hidup, kode sudah dikirim ke email
/// dan harus dimasukkan; false = password benar sudah cukup, akun langsung masuk ([user] terisi).
class LoginRequestResult {
  const LoginRequestResult({required this.requiresCode, this.user});
  final bool requiresCode;
  final AppUserDto? user;
}

/// Login: (1) email + password. Bila Verifikasi Dua Langkah hidup, server mengirim kode ke email dan
/// (2) kode benar -> akun masuk. Bila mati, langkah 1 langsung memasukkan akun.
abstract class LoginDataSource {
  /// Melempar [ApiException] 401 bila akun / password salah.
  Future<LoginRequestResult> requestLogin({required bool isPhone, required String contact, required String password});

  /// Melempar [ApiException] 400 bila kode salah / kedaluwarsa.
  Future<AppUserDto> verifyLogin({required String contact, required String code});
}

class RemoteLoginDataSource implements LoginDataSource {
  RemoteLoginDataSource(this._api);
  final ApiClient _api;

  @override
  Future<LoginRequestResult> requestLogin({required bool isPhone, required String contact, required String password}) async {
    final res = await _api.post('/api/mobile/auth/login', body: {
      'contact_type': isPhone ? 'phone' : 'email',
      'contact': contact,
      'password': password,
    });
    if (res['requires_code'] == false) {
      _api.authToken = res['token'] as String?; // dipakai untuk status online & pesanan
      return LoginRequestResult(requiresCode: false, user: AppUserDto.fromJson(res['user'] as Map<String, dynamic>));
    }
    return const LoginRequestResult(requiresCode: true);
  }

  @override
  Future<AppUserDto> verifyLogin({required String contact, required String code}) async {
    final res = await _api.post('/api/mobile/auth/login/verify', body: {'contact': contact, 'code': code});
    _api.authToken = res['token'] as String?;
    return AppUserDto.fromJson(res['user'] as Map<String, dynamic>);
  }
}

/// Mode dummy (tanpa server): semua login diterima tanpa kode (seperti Verifikasi Dua Langkah mati).
class DummyLoginDataSource implements LoginDataSource {
  static const AppUserDto _user = AppUserDto(id: 'usr_dummy', name: 'Dummy User', email: 'dummy@gmail.com');

  @override
  Future<LoginRequestResult> requestLogin({required bool isPhone, required String contact, required String password}) async =>
      const LoginRequestResult(requiresCode: false, user: _user);

  @override
  Future<AppUserDto> verifyLogin({required String contact, required String code}) async => _user;
}
