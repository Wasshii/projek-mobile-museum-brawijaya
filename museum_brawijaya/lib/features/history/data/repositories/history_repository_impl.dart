import 'package:museum_brawijaya/features/history/data/datasources/history_data_source.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/domain/repositories/history_repository.dart';

/// Implementasi [HistoryRepository]: memanggil [HistoryDataSource] dan memetakan DTO -> entity.
class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._dataSource);
  final HistoryDataSource _dataSource;

  @override
  Future<List<HistoryItem>> getItems() async {
    final dtos = await _dataSource.fetchItems();
    return dtos.map((d) => d.toEntity()).toList(growable: false);
  }

  @override
  Future<Set<String>> getSavedIds(String userId) => _dataSource.fetchSavedIds(userId);

  @override
  Future<bool> toggleSaved({required String userId, required String itemId}) =>
      _dataSource.toggleSaved(userId: userId, itemId: itemId);
}
