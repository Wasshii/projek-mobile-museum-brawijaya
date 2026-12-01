import 'package:museum_brawijaya/features/history/data/models/history_item_dto.dart';

/// Sumber data benda sejarah & bookmark. Sekarang: [DummyHistoryDataSource].
/// Nanti: `RemoteHistoryDataSource` (dan bisa digabung cache lokal di repository).
abstract class HistoryDataSource {
  Future<List<HistoryItemDto>> fetchItems();

  Future<Set<String>> fetchSavedIds(String userId);

  /// Mengembalikan true jika sekarang TERSIMPAN.
  Future<bool> toggleSaved({required String userId, required String itemId});
}
