import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';

/// Memantau masa berlaku kode akses selama aplikasi berjalan.
///  - Saat akses habis (timer di [AccessViewModel] atau saat aplikasi kembali dibuka dari latar belakang),
///    pengguna dibawa ke dashboard walau sedang berada di dalam fitur; dashboard lalu menampilkan pop up
///    "silakan beli tiket lagi".
/// Dipasang sekali di MaterialApp (core/app.dart).
class AccessExpiryWatcher extends ConsumerStatefulWidget {
  const AccessExpiryWatcher({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AccessExpiryWatcher> createState() => _AccessExpiryWatcherState();
}

class _AccessExpiryWatcherState extends ConsumerState<AccessExpiryWatcher> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(accessViewModelProvider.select((s) => s.expiredNotices), (previous, next) {
      if (next > (previous ?? 0)) ref.read(routerProvider).go(AppRoutes.dashboard); // keluar dari fitur
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Timer bisa tertunda saat aplikasi di latar belakang / HP tidur: cek ulang begitu aplikasi aktif lagi.
    if (state == AppLifecycleState.resumed) ref.read(accessViewModelProvider.notifier).checkExpiry();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
