import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/browse_state.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';

/// "Koleksi Tersimpan": benda yang disimpan dari "Lihat Histori" (pencarian nama + tombol kategori).
///
/// Daftar diambil saat halaman dibuka. Jika ikon simpan diklik lagi di sini,
/// ikon kembali kosong + pop up "Telah Dihapus Dari Koleksi", tetapi barisnya
/// BARU hilang saat user keluar lalu membuka halaman Koleksi lagi.
class CollectionViewModel extends Notifier<BrowseState> {
  bool _disposed = false;

  @override
  BrowseState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _load(() => _disposed);
    // Halaman dibuka: simpanan dianggap sudah dilihat -> titik merah di Lihat Histori hilang
    Future.microtask(() => ref.read(savedItemsViewModelProvider.notifier).markSeen());
    return const BrowseState();
  }

  Future<void> _load(bool Function() isDisposed) async {
    final repository = ref.read(historyRepositoryProvider);
    final userId = ref.read(currentUserIdProvider);
    final started = DateTime.now();
    List<HistoryItem> snapshot = const [];
    bool failed = false;
    try {
      final all = await repository.getItems();
      final saved = await repository.getSavedIds(userId);
      snapshot = all.where((e) => saved.contains(e.id)).toList(); // salinan saat halaman dibuka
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
    state = state.copyWith(source: snapshot, isLoading: false, loadFailed: failed);
  }

  /// Lama daftar "tertahan" saat tarik ke bawah (animasi memuat + kerangka berkilau).
  static const Duration refreshMinTime = Duration(milliseconds: 1500);

  /// Tarik ke bawah: ambil ulang benda + simpanan dari server; daftar tertahan minimal 1,5 detik, lalu kembali
  /// ke halaman 1. Baris yang tadi dihapus dari simpanan ikut hilang. Bila gagal, daftar lama dipertahankan.
  Future<void> refresh() async {
    state = state.copyWith(isRefreshing: true);
    Future<List<HistoryItem>?> fetch() async {
      try {
        final repository = ref.read(historyRepositoryProvider);
        final all = await repository.getItems();
        final saved = await repository.getSavedIds(ref.read(currentUserIdProvider));
        return all.where((e) => saved.contains(e.id)).toList();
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
  }

  void setQuery(String value) => state = state.copyWith(query: value, page: 1);

  /// [value] null = tombol "Semua".
  void setCategory(HistoryCategory? value) =>
      state = state.copyWith(category: value, clearCategory: value == null, page: 1);

  void goToPage(int page) => state = state.copyWith(page: page);
}

/// true jika user memang belum menyimpan apa pun (bedakan dari "hasil pencarian kosong").
extension CollectionStateX on BrowseState {
  bool get hasNoSavedItems => !isLoading && source.isEmpty;
}

final collectionViewModelProvider =
    NotifierProvider.autoDispose<CollectionViewModel, BrowseState>(CollectionViewModel.new);
