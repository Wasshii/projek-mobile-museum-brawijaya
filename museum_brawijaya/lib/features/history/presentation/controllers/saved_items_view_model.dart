import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Benda yang disimpan (ikon bookmark) oleh akun aktif.
class SavedItemsState {
  const SavedItemsState({this.ids = const {}, this.isLoaded = false, this.unseen = false});

  final Set<String> ids;
  final bool isLoaded;

  /// Ada benda yang baru disimpan dan belum dilihat di halaman Koleksi Tersimpan.
  final bool unseen;

  bool contains(String id) => ids.contains(id);

  /// Titik merah di ikon Koleksi Tersimpan: hanya bila ada simpanan baru yang belum dilihat.
  /// Hilang saat halaman Koleksi Tersimpan dibuka, atau bila semua simpanan sudah dihapus.
  bool get showDot => unseen && ids.isNotEmpty;
}

/// SUMBER TUNGGAL status simpan. Dipakai bersama oleh "Lihat Histori", "Koleksi Tersimpan", dan detail benda:
/// ubah di satu tempat, semua halaman otomatis ikut berubah.
/// Daftar dimuat ulang otomatis saat akun aktif berganti.
class SavedItemsViewModel extends Notifier<SavedItemsState> {
  @override
  SavedItemsState build() {
    final userId = ref.watch(currentUserIdProvider);
    var disposed = false;
    ref.onDispose(() => disposed = true);
    _load(userId, () => disposed);
    return const SavedItemsState();
  }

  Future<void> _load(String userId, bool Function() isDisposed) async {
    final repository = ref.read(historyRepositoryProvider);
    Set<String> ids = <String>{};
    try {
      ids = await repository.getSavedIds(userId);
    } on Exception {
      ids = <String>{};
    }
    if (isDisposed()) return;
    state = SavedItemsState(ids: ids, isLoaded: true, unseen: state.unseen);
  }

  /// Memuat ulang daftar simpanan dari server (tarik ke bawah di Lihat Histori / Koleksi Tersimpan).
  Future<void> reload() => _load(ref.read(currentUserIdProvider), () => false);

  /// Menyimpan / menghapus. Mengembalikan true jika sekarang TERSIMPAN.
  Future<bool> toggle(String itemId) async {
    final userId = ref.read(currentUserIdProvider);
    final nowSaved = await ref.read(historyRepositoryProvider).toggleSaved(userId: userId, itemId: itemId);
    final next = Set<String>.of(state.ids);
    if (nowSaved) {
      next.add(itemId);
    } else {
      next.remove(itemId);
    }
    // Simpanan baru -> titik merah; semua simpanan dihapus -> titik merah hilang
    state = SavedItemsState(ids: next, isLoaded: true, unseen: nowSaved ? true : (next.isEmpty ? false : state.unseen));
    return nowSaved;
  }

  /// Halaman Koleksi Tersimpan dibuka: simpanan dianggap sudah dilihat.
  void markSeen() {
    if (!state.unseen) return;
    state = SavedItemsState(ids: state.ids, isLoaded: state.isLoaded);
  }
}

final savedItemsViewModelProvider = NotifierProvider<SavedItemsViewModel, SavedItemsState>(SavedItemsViewModel.new);
