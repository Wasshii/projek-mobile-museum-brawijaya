import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/presence/data/datasources/presence_data_source.dart';

class RemotePresenceDataSource implements PresenceDataSource {
  RemotePresenceDataSource(this._api);
  final ApiClient _api;

  @override
  Future<void> heartbeat() async {
    if (_api.authToken == null) return; // belum ada akun masuk
    await _api.post('/api/mobile/presence/heartbeat');
  }

  @override
  Future<void> goOffline() async {
    if (_api.authToken == null) return;
    await _api.post('/api/mobile/presence/offline');
  }
}
