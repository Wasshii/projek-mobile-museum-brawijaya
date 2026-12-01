import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/features/access/presentation/widgets/access_expiry_watcher.dart';
import 'package:museum_brawijaya/features/presence/presentation/widgets/presence_tracker.dart';
import 'package:museum_brawijaya/features/push/presentation/widgets/push_tracker.dart';

class MuseumApp extends ConsumerWidget {
  const MuseumApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Museum Brawijaya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      routerConfig: ref.watch(routerProvider),
      // Melacak status Online / Offline akun, notifikasi push, dan masa berlaku kode akses.
      builder: (context, child) =>
          PresenceTracker(child: PushTracker(child: AccessExpiryWatcher(child: child ?? const SizedBox.shrink()))),
    );
  }
}
