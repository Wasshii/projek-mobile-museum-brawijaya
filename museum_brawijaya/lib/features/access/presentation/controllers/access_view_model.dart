import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Status kode akses.
class AccessState {
  const AccessState({this.unlockedUserId, this.unlockedAt, this.expiresAt, this.gateRequests = 0, this.expiredNotices = 0});

  final String? unlockedUserId;
  final DateTime? unlockedAt;

  /// Akses berakhir pada waktu ini (23:59:59 hari kode dimasukkan, sama dengan aturan server).
  final DateTime? expiresAt;

  /// Naik 1 setiap kali ada yang meminta dashboard menampilkan pop up Kode Akses.
  final int gateRequests;

  /// Naik 1 setiap kali akses akun aktif HABIS saat aplikasi sedang dipakai
  /// (pemantau membawa pengguna ke dashboard + pop up "silakan beli tiket lagi").
  final int expiredNotices;

  AccessState copyWith({String? unlockedUserId, DateTime? unlockedAt, DateTime? expiresAt, int? gateRequests, int? expiredNotices}) => AccessState(
        unlockedUserId: unlockedUserId ?? this.unlockedUserId,
        unlockedAt: unlockedAt ?? this.unlockedAt,
        expiresAt: expiresAt ?? this.expiresAt,
        gateRequests: gateRequests ?? this.gateRequests,
        expiredNotices: expiredNotices ?? this.expiredNotices,
      );

  /// Status terkunci (penghitung tetap dipertahankan).
  AccessState locked({bool notifyExpired = false}) =>
      AccessState(gateRequests: gateRequests, expiredNotices: expiredNotices + (notifyExpired ? 1 : 0));
}

/// Kode akses: membuka fitur sampai 23:59 hari pembelian.
///
/// - Status terbuka DISIMPAN di HP per akun: tidak perlu memasukkan kode lagi setelah aplikasi ditutup,
///   HP dimatikan, atau server dimatikan, selama kodenya belum kedaluwarsa.
/// - Saat akses habis ketika aplikasi sedang dipakai, [AccessState.expiredNotices] naik; pemantau di
///   app membawa pengguna ke dashboard dan menampilkan pop up.
/// - Status terbuka terikat id akunnya, jadi tidak berlaku untuk akun lain.
class AccessViewModel extends Notifier<AccessState> {
  Timer? _expiryTimer;

  @override
  AccessState build() {
    ref.onDispose(() => _expiryTimer?.cancel());
    // Akun aktif berganti (login / ganti akun): muat status akses akun itu dari penyimpanan.
    ref.listen<String>(currentUserIdProvider, (_, next) => unawaited(_restore(next)));
    unawaited(_restore(ref.read(currentUserIdProvider))); // aplikasi baru dibuka
    return const AccessState();
  }

  /// true jika akun aktif punya akses yang belum kedaluwarsa.
  bool get isUnlocked {
    final exp = state.expiresAt;
    return exp != null && state.unlockedUserId == ref.read(currentUserIdProvider) && DateTime.now().isBefore(exp);
  }

  /// Akhir hari (23:59:59) pada tanggal [d].
  static DateTime endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59);

  Future<void> _restore(String userId) async {
    if (userId == kGuestUserId) return;
    DateTime? expiry;
    try {
      expiry = await ref.read(accessRepositoryProvider).loadUnlockExpiry(userId);
    } on Exception {
      return;
    }
    if (ref.read(currentUserIdProvider) != userId || expiry == null) return; // akun sudah berganti lagi
    if (!expiry.isAfter(DateTime.now())) {
      // Sudah kedaluwarsa selagi aplikasi tertutup: cukup terkunci (pop up hanya untuk yang sedang memakai aplikasi)
      unawaited(ref.read(accessRepositoryProvider).clearUnlock(userId));
      return;
    }
    _apply(userId, expiry);
  }

  void _apply(String userId, DateTime expiry) {
    state = AccessState(
      unlockedUserId: userId,
      unlockedAt: DateTime.now(),
      expiresAt: expiry,
      gateRequests: state.gateRequests,
      expiredNotices: state.expiredNotices,
    );
    _schedule(expiry);
  }

  void _schedule(DateTime expiry) {
    _expiryTimer?.cancel();
    final wait = expiry.difference(DateTime.now());
    _expiryTimer = Timer(wait.isNegative ? Duration.zero : wait + const Duration(seconds: 1), checkExpiry);
  }

  /// Memeriksa apakah akses sudah habis. Dipanggil timer dan saat aplikasi kembali dibuka dari latar belakang.
  void checkExpiry() {
    final exp = state.expiresAt;
    final uid = state.unlockedUserId;
    if (exp == null || uid == null) return;
    if (DateTime.now().isBefore(exp)) {
      _schedule(exp);
      return;
    }
    _expiryTimer?.cancel();
    final isCurrent = uid == ref.read(currentUserIdProvider);
    state = state.locked(notifyExpired: isCurrent); // hanya akun yang sedang dipakai yang diberi pop up
    unawaited(ref.read(accessRepositoryProvider).clearUnlock(uid));
  }

  /// Memeriksa kode lewat use case VerifyAccessCode. Jika valid, fitur terbuka sampai 23:59 hari ini
  /// dan statusnya disimpan di HP. Mengembalikan true/false.
  Future<bool> submitCode(String code) async {
    final userId = ref.read(currentUserIdProvider);
    final bool ok;
    try {
      ok = await ref.read(verifyAccessCodeProvider)(userId: userId, code: code);
    } on Exception {
      return false;
    }
    if (!ok) return false;
    final expiry = endOfDay(DateTime.now());
    _apply(userId, expiry);
    unawaited(ref.read(accessRepositoryProvider).saveUnlockExpiry(userId, expiry).catchError((_) {}));
    return true;
  }

  /// Akun dihapus: catatan aksesnya ikut dibuang.
  Future<void> forget(String userId) async {
    if (state.unlockedUserId == userId) {
      _expiryTimer?.cancel();
      state = state.locked();
    }
    try {
      await ref.read(accessRepositoryProvider).clearUnlock(userId);
    } on Exception {
      // diabaikan
    }
  }

  /// Minta dashboard menampilkan pop up Kode Akses.
  void requestGate() => state = state.copyWith(gateRequests: state.gateRequests + 1);
}

final accessViewModelProvider = NotifierProvider<AccessViewModel, AccessState>(AccessViewModel.new);
