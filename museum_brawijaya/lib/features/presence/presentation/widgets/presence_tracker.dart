import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Pelacak status Online / Offline akun yang sedang masuk.
///
/// Online  = ada akun masuk DAN aplikasi sedang dibuka: kirim "heartbeat" ke server
///           sekarang dan lalu tiap 60 detik.
/// Offline = Log Out, atau aplikasi ke latar belakang: kirim "offline" ke server.
///           Jika aplikasi ditutup paksa / HP mati, server menganggap Offline sendiri
///           setelah heartbeat berhenti (config/presence.js di backend).
///
/// Dipasang sekali di `MaterialApp.router(builder: ...)` pada core/app.dart.
class PresenceTracker extends ConsumerStatefulWidget {
  const PresenceTracker({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PresenceTracker> createState() => _PresenceTrackerState();
}

class _PresenceTrackerState extends ConsumerState<PresenceTracker> with WidgetsBindingObserver {
  static const Duration _interval = Duration(seconds: 60);

  Timer? _timer;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Sesi tersimpan: akun sudah masuk saat aplikasi dibuka, jadi mulai kirim status "Online" sekarang.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  bool get _loggedIn => ref.read(authViewModelProvider) != null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Versi web: pindah tab browser BUKAN berarti keluar dari aplikasi, jadi status tetap Online
    // (server otomatis menganggap Offline setelah tab ditutup dan sinyal berhenti).
    if (kIsWeb) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _foreground = true;
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _foreground = false;
      case AppLifecycleState.inactive:
        return; // jeda singkat (mis. dialog izin) bukan berarti keluar dari aplikasi
    }
    _sync();
  }

  /// Menyesuaikan timer dengan keadaan sekarang (login + aplikasi terbuka).
  void _sync() {
    final active = _foreground && _loggedIn;
    if (active && _timer == null) {
      unawaited(_ping());
      _timer = Timer.periodic(_interval, (_) => unawaited(_ping()));
    } else if (!active && _timer != null) {
      _timer!.cancel();
      _timer = null;
      unawaited(_away());
    }
  }

  Future<void> _ping() async {
    try {
      await ref.read(presenceDataSourceProvider).heartbeat();
    } on Exception {
      // Gagal sesaat (sinyal hilang) tidak apa-apa: heartbeat berikutnya mencoba lagi.
    }
  }

  Future<void> _away() async {
    final api = ref.read(apiClientProvider);
    final token = api.authToken;
    try {
      await ref.read(presenceDataSourceProvider).goOffline();
    } on Exception {
      // Server tetap menganggap Offline setelah heartbeat berhenti.
    }
    // Setelah Log Out, token lama dibuang (kecuali sudah ada akun baru yang masuk).
    if (mounted && !_loggedIn && api.authToken == token) api.authToken = null;
  }

  @override
  Widget build(BuildContext context) {
    // Login / Log Out / daftar akun baru -> sesuaikan timer.
    // Ganti akun (timer sudah berjalan) -> akun baru langsung dilaporkan Online.
    ref.listen<AppUser?>(authViewModelProvider, (previous, next) {
      _sync();
      if (previous != null && next != null && previous.id != next.id) unawaited(_ping());
    });
    return widget.child;
  }
}
