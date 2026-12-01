import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';
import 'package:museum_brawijaya/features/auth/data/models/registration_request_dto.dart';

/// Sumber data akun yang memanggil backend (`/api/mobile/auth/...`).
/// Akun yang dibuat di sini otomatis muncul di menu Data User (web admin).
class RemoteAuthDataSource implements AuthDataSource {
  RemoteAuthDataSource(this._api);
  final ApiClient _api;

  /// Kode yang sudah dinyatakan benar oleh server (kunci = email / nomor lengkap).
  /// Dikirim lagi saat register supaya server bisa memastikan sekali lagi.
  final Map<String, String> _verifiedCodes = {};

  String _type(bool isPhone) => isPhone ? 'phone' : 'email';

  @override
  Future<bool> isContactRegistered({required bool isPhone, required String contact}) async {
    final res = await _api.post(
      '/api/mobile/auth/contact-exists',
      body: {'contact_type': _type(isPhone), 'contact': contact},
    );
    return res['exists'] == true;
  }

  @override
  Future<void> sendVerificationCode({required bool isPhone, required String contact}) async {
    await _api.post(
      '/api/mobile/auth/send-code',
      body: {'contact_type': _type(isPhone), 'contact': contact},
    );
  }

  @override
  Future<bool> verifyCode({required String contact, required String code}) async {
    try {
      await _api.post('/api/mobile/auth/verify-code', body: {'contact': contact, 'code': code});
      _verifiedCodes[contact] = code;
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 400) return false; // kode salah / kedaluwarsa
      rethrow; // masalah jaringan / server -> ditangani ViewModel
    }
  }

  @override
  Future<AppUserDto> register(RegistrationRequestDto request) async {
    final res = await _api.post(
      '/api/mobile/auth/register',
      body: {...request.toJson(), 'code': _verifiedCodes[request.contact] ?? ''},
    );
    _verifiedCodes.remove(request.contact);
    _api.authToken = res['token'] as String?; // dipakai untuk status online
    return AppUserDto.fromJson(res['user'] as Map<String, dynamic>);
  }
}
