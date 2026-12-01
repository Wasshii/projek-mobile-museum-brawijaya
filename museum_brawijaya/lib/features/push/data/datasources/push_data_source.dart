import 'package:museum_brawijaya/core/network/api_client.dart';

/// Mendaftarkan "alamat" HP (token FCM) ke server supaya notifikasi bisa dikirim ke HP ini.
abstract class PushDataSource {
  Future<void> register({required String token, required String platform});

  /// Dipanggil saat Log Out: HP ini berhenti menerima notifikasi akun tersebut.
  Future<void> unregister({required String token, required String platform});
}

class RemotePushDataSource implements PushDataSource {
  RemotePushDataSource(this._api);
  final ApiClient _api;

  @override
  Future<void> register({required String token, required String platform}) async {
    await _api.post('/api/mobile/devices', body: {'token': token, 'platform': platform});
  }

  @override
  Future<void> unregister({required String token, required String platform}) async {
    await _api.post('/api/mobile/devices/remove', body: {'token': token, 'platform': platform});
  }
}

/// Mode dummy (tanpa server): tidak melakukan apa pun.
class DummyPushDataSource implements PushDataSource {
  @override
  Future<void> register({required String token, required String platform}) async {}

  @override
  Future<void> unregister({required String token, required String platform}) async {}
}
