import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/app.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_config.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Android
    statusBarBrightness: Brightness.light, // iOS
  ));

  // Pulihkan sesi login yang tersimpan: akun tetap masuk walau aplikasi sempat ditutup.
  final SessionStore store = ApiConfig.useDummy ? MemorySessionStore() : SecureSessionStore();
  final saved = await store.load();

  // ProviderScope = tempat semua provider Riverpod hidup (data source, repository, ViewModel).
  runApp(ProviderScope(
    overrides: [
      sessionStoreProvider.overrideWithValue(store),
      initialSessionProvider.overrideWithValue(saved),
    ],
    child: const MuseumApp(),
  ));
}
