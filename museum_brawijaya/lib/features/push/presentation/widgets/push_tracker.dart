import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/push/presentation/controllers/pending_route.dart';

/// Notifikasi push (Firebase Cloud Messaging).
///
///  - Setelah masuk: meminta izin notifikasi, mengambil token HP, lalu mendaftarkannya ke server.
///  - Saat Log Out: token HP dilepas dari akun (HP tidak lagi menerima notifikasinya).
///  - Aplikasi DITUTUP / di latar belakang: notifikasi tampil di bilah notifikasi HP (oleh sistem),
///    dengan logo aplikasi. Ketuk -> halaman Ulasan.
///  - Aplikasi sedang DIBUKA: pesan tampil sebagai banner singkat di dalam aplikasi.
///
/// Jika Firebase belum disiapkan (google-services.json belum ada), fitur ini mati tanpa
/// mengganggu bagian aplikasi lain.
class PushTracker extends ConsumerStatefulWidget {
  const PushTracker({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PushTracker> createState() => _PushTrackerState();
}

class _PushTrackerState extends ConsumerState<PushTracker> {
  bool _firebaseReady = false;
  bool _firebaseUnavailable = false;
  String? _token;
  final List<StreamSubscription<Object?>> _subs = [];

  String get _platform => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  bool get _loggedIn => ref.read(authViewModelProvider) != null;

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  /// Saat aplikasi dibuka: siapkan Firebase (supaya notifikasi yang membuka aplikasi terbaca),
  /// dan bila akun sudah masuk (sesi tersimpan) daftarkan HP ke server.
  Future<void> _bootstrap() async {
    if (!await _ensureFirebase()) return;
    if (_loggedIn) await _onLogin();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    super.dispose();
  }

  Future<bool> _ensureFirebase() async {
    if (_firebaseReady) return true;
    if (_firebaseUnavailable) return false;
    if (kIsWeb) {
      _firebaseUnavailable = true; // versi web (uji coba) tidak memakai notifikasi push
      return false;
    }
    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
      await _listen();
      return true;
    } on Exception {
      _firebaseUnavailable = true; // Firebase belum dikonfigurasi: notifikasi push dimatikan
      return false;
    }
  }

  Future<void> _listen() async {
    final messaging = FirebaseMessaging.instance;
    _subs
      ..add(messaging.onTokenRefresh.listen((t) {
        _token = t;
        if (_loggedIn) unawaited(_register(t));
      }))
      ..add(FirebaseMessaging.onMessage.listen(_showInApp))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_open));

    // Aplikasi dibuka dengan mengetuk notifikasi saat benar-benar tertutup. Dibaca SEKARANG
    // (saat aplikasi mulai) supaya tidak "tertinggal" lalu membuka halaman yang salah setelah login.
    // Halaman dibuka oleh dashboard lewat pendingRouteProvider; bila belum masuk, diabaikan.
    final initial = await messaging.getInitialMessage();
    if (initial != null && initial.data['type'] == 'review_reply' && _loggedIn) {
      ref.read(pendingRouteProvider.notifier).set(AppRoutes.reviews);
    }
  }

  Future<void> _register(String token) async {
    try {
      await ref.read(pushDataSourceProvider).register(token: token, platform: _platform);
    } on Exception {
      // Gagal sesaat (sinyal hilang): token dikirim lagi saat berikutnya masuk / token berubah.
    }
  }

  Future<void> _onLogin() async {
    if (!await _ensureFirebase()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(); // Android 13+ / iOS: izin menampilkan notifikasi
      final token = await messaging.getToken();
      if (token == null || !mounted || !_loggedIn) return;
      _token = token;
      await _register(token);
    } on Exception {
      // Izin ditolak / layanan Google tidak tersedia: aplikasi tetap berjalan normal.
    }
  }

  /// Dipanggil langsung saat Log Out, SEBELUM token akun dibuang (lihat PresenceTracker).
  void _onLogout() {
    final token = _token;
    if (token == null) return;
    _token = null;
    unawaited(
      ref.read(pushDataSourceProvider).unregister(token: token, platform: _platform).catchError((Object _) {}),
    );
  }

  void _showInApp(RemoteMessage message) {
    final n = message.notification;
    if (n == null || !mounted) return;
    final text = [n.title, n.body].where((e) => e != null && e.isNotEmpty).join(': ');
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(text, maxLines: 3, overflow: TextOverflow.ellipsis),
        action: SnackBarAction(label: 'Lihat', onPressed: () => _open(message)),
      ),
    );
  }

  void _open(RemoteMessage message) {
    if (message.data['type'] == 'review_reply' && _loggedIn) {
      ref.read(routerProvider).go(AppRoutes.reviews);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppUser?>(authViewModelProvider, (previous, next) {
      if (previous == null && next != null) {
        unawaited(_onLogin());
      } else if (previous != null && next == null) {
        _onLogout();
      } else if (previous != null && next != null && previous.id != next.id) {
        unawaited(_onLogin()); // ganti akun: HP didaftarkan ke akun yang baru (token berpindah di server)
      }
    });
    return widget.child;
  }
}
