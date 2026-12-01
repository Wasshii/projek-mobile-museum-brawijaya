import 'package:museum_brawijaya/features/history/data/datasources/history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/datasources/history_dummy_data.dart';
import 'package:museum_brawijaya/features/history/data/models/history_item_dto.dart';

/// Dummy: daftar benda dari [kDummyHistoryItems]; benda yang disimpan user
/// ditaruh di memori per akun (hilang saat aplikasi dimuat ulang).
class DummyHistoryDataSource implements HistoryDataSource {
  final Map<String, Set<String>> _savedByUser = {};

  @override
  Future<List<HistoryItemDto>> fetchItems() async => [
        for (final d in kDummyHistoryItems)
          HistoryItemDto(
            id: d.id,
            name: d.name,
            category: d.category,
            year: d.year,
            image: d.image,
            story: 'Cerita contoh untuk ${d.name}. Isi sebenarnya diisi admin lewat menu Koleksi Sejarah di web.',
            identity: 'Identitas contoh untuk ${d.name}.',
          ),
      ];

  @override
  Future<Set<String>> fetchSavedIds(String userId) async => Set<String>.of(_savedByUser[userId] ?? const <String>{});

  @override
  Future<bool> toggleSaved({required String userId, required String itemId}) async {
    final saved = _savedByUser.putIfAbsent(userId, () => <String>{});
    if (saved.remove(itemId)) return false;
    saved.add(itemId);
    return true;
  }
}
