import 'dart:async';

import 'package:flutter/material.dart';

/// Dipakai halaman yang punya ikon simpan (bookmark):
/// showSaveToast(nowSaved) memunculkan pop up dari atas
/// ("Telah Disimpan" / "Telah Dihapus Dari Koleksi") selama 3 detik.
/// Penyimpanannya sendiri dilakukan ViewModel (HistoryBrowseViewModel.toggleSaved);
/// mixin ini hanya mengurus pop up-nya.
/// Pasang di Stack:  TopToast(visible: toastOn, message: lc.t(toastKey), onDismiss: hideToast)
mixin SaveToastMixin<T extends StatefulWidget> on State<T> {
  static const int toastSeconds = 3; // lama pop up tampil

  bool toastOn = false;
  String toastKey = 'hist_saved';
  Timer? _toastTimer;

  /// [nowSaved] = hasil toggleSaved dari ViewModel (true = baru disimpan).
  void showSaveToast(bool nowSaved) {
    if (!mounted) return;
    _toastTimer?.cancel();
    setState(() {
      toastKey = nowSaved ? 'hist_saved' : 'hist_removed';
      toastOn = true;
    });
    _toastTimer = Timer(const Duration(seconds: toastSeconds), () {
      if (mounted) setState(() => toastOn = false);
    });
  }

  void hideToast() {
    _toastTimer?.cancel();
    if (mounted) setState(() => toastOn = false);
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }
}
