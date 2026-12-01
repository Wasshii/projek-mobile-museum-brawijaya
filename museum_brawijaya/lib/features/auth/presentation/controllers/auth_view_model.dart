import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';

/// Akun yang sedang masuk (state = [AppUser], atau null bila belum ada).
/// Satu instance untuk seluruh aplikasi.
///
/// Satu HP boleh menyimpan BEBERAPA akun ([accounts]); hanya satu yang aktif (= state).
/// Semua akun tersimpan di HP supaya TETAP MASUK setelah aplikasi ditutup dan dibuka lagi.
class AuthViewModel extends Notifier<AppUser?> {
  SessionBook _book = SessionBook.empty;

  @override
  AppUser? build() {
    // Server menolak sesi (token kedaluwarsa / akun dihapus) -> akun aktif keluar otomatis
    ref.read(apiClientProvider).onUnauthorized = logout;
    // Akun dari sesi yang tersimpan (null bila belum pernah masuk)
    _book = ref.read(initialSessionProvider);
    return _book.active?.user;
  }

  bool get isLoggedIn => state != null;

  /// Id akun aktif, atau [kGuestUserId] bila belum ada.
  String get userId => state?.id ?? kGuestUserId;
  String get userName => state?.name ?? '';

  /// Semua akun di HP ini; akun yang aktif selalu paling atas.
  List<AppUser> get accounts {
    final users = _book.accounts.map((s) => s.user).toList();
    final i = users.indexWhere((u) => u.id == state?.id);
    if (i > 0) users.insert(0, users.removeAt(i));
    return users;
  }

  /// Dipanggil setelah login / daftar berhasil: akun ini ditambahkan ke daftar (atau diperbarui
  /// bila sudah ada) dan menjadi akun aktif. Tokennya diambil dari klien jaringan.
  void setUser(AppUser user) {
    final token = ref.read(apiClientProvider).authToken;
    if (token != null) {
      _book = _book.withAccount(StoredSession(token: token, user: user));
      _persist();
    }
    state = user;
  }

  /// Pindah ke akun lain yang sudah tersimpan di HP ini.
  Future<void> switchTo(String userId) async {
    if (state?.id == userId) return;
    final target = _book.byId(userId);
    if (target == null) return;

    // Akun yang ditinggalkan dilaporkan Offline lebih dulu (tokennya masih terpasang).
    try {
      await ref.read(presenceDataSourceProvider).goOffline().timeout(const Duration(seconds: 2));
    } on Exception {
      // Gagal / lambat: server tetap menganggap Offline setelah heartbeat berhenti.
    }

    ref.read(apiClientProvider).authToken = target.token;
    _book = _book.withActive(userId);
    _persist();
    state = target.user;
  }

  /// Log Out / akun dihapus: HANYA akun aktif yang dibuang dari HP ini.
  /// Akun lain tetap tersimpan, tetapi tidak ada yang aktif sampai pengguna masuk lagi.
  void logout() {
    final current = state;
    if (current == null) return;
    _book = _book.without(current.id);
    _persist();
    state = null;
  }

  void _persist() => unawaited(ref.read(sessionStoreProvider).save(_book));
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AppUser?>(AuthViewModel.new);

/// Id akun aktif (otomatis berubah saat login / logout / ganti akun).
final currentUserIdProvider = Provider<String>((ref) => ref.watch(authViewModelProvider)?.id ?? kGuestUserId);

/// Nama akun aktif.
final currentUserNameProvider = Provider<String>((ref) => ref.watch(authViewModelProvider)?.name ?? '');
