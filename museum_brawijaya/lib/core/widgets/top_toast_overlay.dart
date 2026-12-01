import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/widgets/top_toast.dart';

/// Menampilkan [TopToast] di atas SEMUA halaman (termasuk pop up dari bawah dan halaman yang
/// sedang ditutup): turun dari atas, bertahan [stay], lalu naik lagi.
///
/// Future selesai SETELAH pop up naik kembali, jadi pemanggil bisa menunggunya sebelum
/// melanjutkan (mis. ganti akun / Log Out baru dijalankan setelah jeda 5 detik).
/// Pop up bisa digeser ke kanan untuk menutupnya lebih cepat; jeda tetap berjalan.
Future<void> showTopToast(
  BuildContext context,
  String message, {
  Duration stay = const Duration(seconds: 5),
}) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  final visible = ValueNotifier<bool>(false);
  final entry = OverlayEntry(
    builder: (_) => Material(
      type: MaterialType.transparency,
      child: ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (_, on, __) => Stack(children: [TopToast(visible: on, message: message)]),
      ),
    ),
  );
  overlay.insert(entry);
  await Future<void>.delayed(const Duration(milliseconds: 60)); // beri waktu agar animasi turun terlihat
  visible.value = true;
  await Future<void>.delayed(stay);
  visible.value = false;
  await Future<void>.delayed(const Duration(milliseconds: 450)); // animasi naik selesai
  entry.remove();
  visible.dispose();
}
