import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Halaman tujuan yang menunggu dibuka setelah aplikasi siap
/// (mis. aplikasi dibuka dengan mengetuk notifikasi saat benar-benar tertutup).
/// Dashboard membukanya begitu tampil, sehingga tidak bertabrakan dengan splash.
class PendingRoute extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? route) => state = route;
}

final pendingRouteProvider = NotifierProvider<PendingRoute, String?>(PendingRoute.new);
