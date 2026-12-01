import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

const Color kPagerGrey = Color(0xFFBDBDBD);

/// Nomor halaman di bagian bawah layar: 1 2 3 ... (5 nomor per blok, "…" untuk lompat blok).
/// Dipakai Lihat Histori, Koleksi, dan Riwayat Tiket.
class PagerBar extends StatelessWidget {
  const PagerBar({super.key, required this.page, required this.total, required this.onPage, this.emptyLabel = '0'});
  final int page; // 0 jika tidak ada hasil
  final int total;
  final ValueChanged<int> onPage;

  /// Angka yang ditampilkan saat tidak ada hasil (Lihat Histori / Koleksi Tersimpan memakai '1').
  final String emptyLabel;

  static const int _window = 5;

  @override
  Widget build(BuildContext context) {
    if (total == 0) {
      return Center(child: _PageNumber(label: emptyLabel, active: true, onTap: null));
    }
    final blockStart = ((page - 1) ~/ _window) * _window + 1;
    final blockEnd = math.min(blockStart + _window - 1, total);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (blockStart > 1) _PageNumber(label: '…', active: false, onTap: () => onPage(blockStart - 1)),
        for (int p = blockStart; p <= blockEnd; p++) _PageNumber(label: '$p', active: p == page, onTap: () => onPage(p)),
        if (blockEnd < total) _PageNumber(label: '…', active: false, onTap: () => onPage(blockEnd + 1)),
      ],
    );
  }
}

class _PageNumber extends StatelessWidget {
  const _PageNumber({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: active ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.only(bottom: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? Colors.black : Colors.transparent, width: 2)),
          ),
          child: Text(label, style: AppTextStyles.dash(size: 24, weight: FontWeight.w600, color: active ? Colors.black : kPagerGrey, height: 1.2)),
        ),
      ),
    );
  }
}
