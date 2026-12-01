import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';

/// KONTRAK data benda sejarah & koleksi yang disimpan user.
/// Implementasi sekarang: `DummyHistoryRepository`. Nanti: `ApiHistoryRepository`.
abstract class HistoryRepository {
  /// Semua benda sejarah museum.
  Future<List<HistoryItem>> getItems();

  /// Id benda yang disimpan (ikon bookmark) oleh [userId].
  Future<Set<String>> getSavedIds(String userId);

  /// Simpan / hapus. Mengembalikan true jika sekarang TERSIMPAN.
  Future<bool> toggleSaved({required String userId, required String itemId});
}
