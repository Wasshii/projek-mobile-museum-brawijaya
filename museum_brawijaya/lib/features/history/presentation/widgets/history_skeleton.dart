import 'package:flutter/material.dart';

/// Kerangka baris benda berwarna abu-abu dengan kilau yang bergerak ("glossy"), tampil selama daftar
/// dimuat ulang. Bentuknya mengikuti HistoryRow: foto, dua baris teks, ikon simpan, dan panah.
class HistorySkeletonList extends StatefulWidget {
  const HistorySkeletonList({super.key, this.rows = 8, this.dark = false});
  final int rows;

  /// true = untuk latar hitam (Koleksi): kerangka abu-abu gelap.
  final bool dark;

  @override
  State<HistorySkeletonList> createState() => _HistorySkeletonListState();
}

class _HistorySkeletonListState extends State<HistorySkeletonList> with SingleTickerProviderStateMixin {
  Color get _base => widget.dark ? const Color(0xFF26262F) : const Color(0xFFCFCFD3);
  Color get _shine => widget.dark ? const Color(0xFF3A3A46) : const Color(0xFFF6F6F8);

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(double w, double h, {double r = 6}) =>
      Container(width: w, height: h, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(r)));

  Widget _row() => Padding(
        padding: const EdgeInsets.only(bottom: 19),
        child: Row(
          children: [
            _bar(64, 64, r: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_bar(150, 12), const SizedBox(height: 10), _bar(96, 10)],
              ),
            ),
            _bar(14, 18, r: 3),
            const SizedBox(width: 14),
            _bar(26, 26, r: 13),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = _c.value;
        // sorot cahaya miring yang bergerak dari kiri ke kanan
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-1.6 + 3.2 * t, -0.5),
            end: Alignment(-0.6 + 3.2 * t, 0.5),
            colors: [_base, _shine, _base],
            stops: const [0.3, 0.5, 0.7],
          ).createShader(rect),
          child: child,
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 14, 30, 0),
        child: Column(children: [for (var i = 0; i < widget.rows; i++) _row()]),
      ),
    );
  }
}
