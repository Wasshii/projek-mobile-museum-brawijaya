import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/history/data/datasources/history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/models/history_item_dto.dart';

/// Sumber data yang memanggil backend. Benda sejarah = menu Koleksi Sejarah di web admin;
/// benda yang disimpan tiap akun tersimpan di tabel koleksi_tersimpan.
class RemoteHistoryDataSource implements HistoryDataSource {
  RemoteHistoryDataSource(this._api);
  final ApiClient _api;

  @override
  Future<List<HistoryItemDto>> fetchItems() async {
    final res = await _api.get('/api/mobile/collections');
    return (res['items'] as List<dynamic>)
        .map((e) => HistoryItemDto.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// Akun ditentukan dari token login, bukan dari [userId].
  @override
  Future<Set<String>> fetchSavedIds(String userId) async {
    final res = await _api.get('/api/mobile/collections/saved');
    return (res['ids'] as List<dynamic>).map((e) => '$e').toSet();
  }

  @override
  Future<bool> toggleSaved({required String userId, required String itemId}) async {
    final res = await _api.post('/api/mobile/collections/$itemId/toggle-save');
    return res['saved'] == true;
  }
}
