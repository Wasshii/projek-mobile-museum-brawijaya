import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/account/domain/entities/account_security.dart';

/// Pengelolaan akun milik pengguna sendiri.
abstract class AccountDataSource {
  /// Menghapus akun secara permanen. Setelah ini email / nomor tidak bisa dipakai login lagi.
  Future<void> deleteAccount();

  /// Status keamanan akun (Verifikasi Dua Langkah, email, nomor) menurut server.
  Future<AccountSecurity> fetchSecurity();

  /// Menghidupkan / mematikan Verifikasi Dua Langkah; mengembalikan status terbaru.
  /// Melempar [ApiException] kode `email_required` bila akun belum punya email tertaut.
  Future<bool> setTwoStep(bool enabled);
}

class RemoteAccountDataSource implements AccountDataSource {
  RemoteAccountDataSource(this._api);
  final ApiClient _api;

  @override
  Future<void> deleteAccount() async {
    await _api.delete('/api/mobile/account');
  }

  @override
  Future<AccountSecurity> fetchSecurity() async {
    final res = await _api.get('/api/mobile/account/security');
    return AccountSecurity(twoStep: res['two_step'] == true, email: res['email'] as String?, phone: res['phone'] as String?);
  }

  @override
  Future<bool> setTwoStep(bool enabled) async {
    final res = await _api.put('/api/mobile/account/two-step', body: {'enabled': enabled});
    return res['two_step'] == true;
  }
}

/// Mode dummy (tanpa server): tidak ada yang dihapus di server; status 2 langkah hanya di memori.
class DummyAccountDataSource implements AccountDataSource {
  bool _twoStep = false;

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<AccountSecurity> fetchSecurity() async => AccountSecurity(twoStep: _twoStep);

  @override
  Future<bool> setTwoStep(bool enabled) async => _twoStep = enabled;
}
