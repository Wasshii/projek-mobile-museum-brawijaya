import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/browse_state.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';

/// Halaman "Lihat Histori": semua benda + pencarian + filter jenis + halaman.
///
/// Semua filter digabung (AND): keyword + tombol jenis -> daftar yang cocok
/// -> dipotong 10 per halaman. Contoh: cari "Perahu" -> kartu Perahu muncul;
/// klik "Mata Uang" -> kosong; klik "Kendaraan" -> kartu Perahu muncul lagi.
class HistoryListViewModel extends Notifier<BrowseState> {
  bool _disposed = false;

  @override
  BrowseState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _load(() => _disposed);
    return const BrowseState();
  }

  Future<void> _load(bool Function() isDisposed) async {
    final repository = ref.read(historyRepositoryProvider);
    final started = DateTime.now();
    List<HistoryItem> items = const [];
    bool failed = false;
    try {
      items = await repository.getItems();
    } on Exception {
      failed = true; // gagal terhubung ke server (kondisi nyata, bukan simulasi)
    }
    // Peringatan "gagal terhubung" baru muncul setelah animasi berkilau berjalan penuh sebentar. Daftar berisi / kosong
    // biasa tidak ditunda (tampil begitu data selesai dimuat).
    if (failed) {
      final left = refreshMinTime - DateTime.now().difference(started);
      if (left > Duration.zero) await Future<void>.delayed(left);
    }
    if (isDisposed()) return;
    state = state.copyWith(source: items, isLoading: false, loadFailed: failed);
  }

  /// Lama daftar "tertahan" saat tarik ke bawah (animasi memuat + kerangka berkilau).
  static const Duration refreshMinTime = Duration(milliseconds: 1500);

  /// Tarik ke bawah: ambil ulang benda dari server (mis. benda baru dari web admin). Daftar tertahan
  /// minimal 1,5 detik dengan kerangka abu-abu berkilau, lalu kembali ke halaman 1 dengan data terbaru.
  /// Bila gagal (sinyal hilang), daftar lama dipertahankan.
  Future<void> refresh() async {
    state = state.copyWith(isRefreshing: true);
    Future<List<HistoryItem>?> fetch() async {
      try {
        return await ref.read(historyRepositoryProvider).getItems();
      } on Exception {
        return null;
      }
    }

    final result = fetch();
    await Future.wait<Object?>([result, Future<void>.delayed(refreshMinTime)]);
    final items = await result;
    if (_disposed) return;
    state = state.copyWith(
      source: items ?? state.source,
      isLoading: false,
      page: 1,
      refreshCount: state.refreshCount + 1,
      isRefreshing: false,
      loadFailed: items == null,
    );
    await ref.read(savedItemsViewModelProvider.notifier).reload();
  }

  void setQuery(String value) => state = state.copyWith(query: value, page: 1);

  /// [value] null = tombol "Semua".
  void setCategory(HistoryCategory? value) =>
      state = state.copyWith(category: value, clearCategory: value == null, page: 1);

  void goToPage(int page) => state = state.copyWith(page: page);
}

final historyListViewModelProvider =
    NotifierProvider.autoDispose<HistoryListViewModel, BrowseState>(HistoryListViewModel.new);
