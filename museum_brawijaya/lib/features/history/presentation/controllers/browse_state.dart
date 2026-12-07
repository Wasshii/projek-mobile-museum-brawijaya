import 'dart:math' as math;

import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/domain/usecases/filter_history_items.dart';

/// State untuk halaman yang menampilkan daftar benda dengan pencarian dan halaman
/// (angka 1, 2, 3 ...): "Lihat Histori" dan "Koleksi".
class BrowseState {
  const BrowseState({
    this.source = const [],
    this.isLoading = true,
    this.query = '',
    this.page = 1,
    this.category,
    this.refreshCount = 0,
    this.isRefreshing = false,
    this.loadFailed = false,
  });

  /// Jumlah benda per halaman (angka 1 2 3 ... di bawah).
  static const int pageSize = 10;

  /// Daftar yang dicari / disaring (sebelum filter).
  final List<HistoryItem> source;
  final bool isLoading;
  final String query;
  final int page;

  /// Filter jenis. null = Semua (Koleksi tidak memakai filter jenis).
  final HistoryCategory? category;

  /// Naik setiap daftar dimuat ulang (tarik ke bawah): daftar kembali ke posisi paling atas.
  final int refreshCount;

  /// true selama tarik-untuk-muat-ulang berjalan: baris benda diganti kerangka abu-abu berkilau.
  final bool isRefreshing;

  /// true bila pemuatan terakhir GAGAL terhubung ke server (bukan sekadar daftar kosong).
  final bool loadFailed;

  List<HistoryItem> get filtered => const FilterHistoryItems()(source, query: query, category: category);

  /// 0 jika tidak ada hasil.
  int get totalPages => (filtered.length + pageSize - 1) ~/ pageSize;

  int get currentPage => totalPages == 0 ? 0 : page;

  List<HistoryItem> get pageItems {
    final list = filtered;
    if (list.isEmpty) return const [];
    return list.sublist((currentPage - 1) * pageSize, math.min(currentPage * pageSize, list.length));
  }

  BrowseState copyWith({
    List<HistoryItem>? source,
    bool? isLoading,
    String? query,
    int? page,
    HistoryCategory? category,
    bool clearCategory = false,
    int? refreshCount,
    bool? isRefreshing,
    bool? loadFailed,
  }) =>
      BrowseState(
        source: source ?? this.source,
        isLoading: isLoading ?? this.isLoading,
        query: query ?? this.query,
        page: page ?? this.page,
        category: clearCategory ? null : (category ?? this.category),
        refreshCount: refreshCount ?? this.refreshCount,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        loadFailed: loadFailed ?? this.loadFailed,
      );
}
