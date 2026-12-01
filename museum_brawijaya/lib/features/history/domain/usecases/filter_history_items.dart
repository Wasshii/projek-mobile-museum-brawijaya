import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';

/// ATURAN BISNIS pencarian histori: filter gabungan (AND) ->
/// nama mengandung [query] dan jenis sesuai ([category] null = Semua).
class FilterHistoryItems {
  const FilterHistoryItems();

  List<HistoryItem> call(Iterable<HistoryItem> source, {String query = '', HistoryCategory? category}) {
    final q = query.trim().toLowerCase();
    return source
        .where((e) => (category == null || e.category == category) && (q.isEmpty || e.name.toLowerCase().contains(q)))
        .toList();
  }
}
