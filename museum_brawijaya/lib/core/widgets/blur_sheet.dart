import 'dart:ui';

import 'package:flutter/material.dart';

/// Menampilkan "sheet" yang muncul dari bawah ke atas dengan latar blur gelap.
/// Dibuat sendiri (bukan showModalBottomSheet) supaya blur dan gerakannya persis seperti desain.
///
/// Isi sheet dibungkus [BlurSheet] (garis pegangan + bisa digeser ke bawah untuk menutup).
/// Mengembalikan nilai yang diberikan ke `Navigator.pop(context, nilai)`.
Future<T?> showBlurSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'sheet',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, anim, secondary) => Material(type: MaterialType.transparency, child: builder(ctx)),
    transitionBuilder: (ctx, anim, secondary, child) {
      final t = Curves.easeOut.transform(anim.value);
      final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(parent: anim, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic),
      );
      return Stack(
        children: [
          // Ketuk area gelap = tutup (tetap menghormati PopScope di dalam sheet)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(ctx).maybePop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14 * t, sigmaY: 14 * t),
                child: ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.5 * t)),
              ),
            ),
          ),
          Align(alignment: Alignment.bottomCenter, child: SlideTransition(position: slide, child: child)),
        ],
      );
    },
  );
}

/// Kerangka sheet: sudut atas membulat, garis pegangan di atas, dan bisa ditutup dengan
/// menggeser garis pegangan ke bawah (sheet ikut turun mengikuti jari).
class BlurSheet extends StatefulWidget {
  const BlurSheet({
    super.key,
    required this.color,
    required this.handleColor,
    required this.child,
    this.radius = 50,
    this.canDrag = true,
  });

  final Color color;
  final Color handleColor;
  final Widget child;
  final double radius;

  /// false = tidak bisa digeser / ditutup (mis. saat proses hapus akun sedang berjalan).
  final bool canDrag;

  @override
  State<BlurSheet> createState() => _BlurSheetState();
}

class _BlurSheetState extends State<BlurSheet> {
  double _dy = 0; // jarak sheet turun mengikuti jari
  bool _dragging = false;

  Future<void> _end(DragEndDetails d) async {
    final fling = (d.primaryVelocity ?? 0) > 700;
    if (_dy > 90 || fling) {
      final closed = await Navigator.of(context).maybePop();
      if (closed || !mounted) return; // bila tidak boleh ditutup, sheet kembali ke atas di bawah
    }
    setState(() {
      _dragging = false;
      _dy = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: _dragging ? 0 : 220),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, _dy, 0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.vertical(top: Radius.circular(widget.radius)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: widget.canDrag ? (_) => setState(() => _dragging = true) : null,
              onVerticalDragUpdate:
                  widget.canDrag ? (d) => setState(() => _dy = (_dy + d.delta.dy).clamp(0.0, 600.0)) : null,
              onVerticalDragEnd: widget.canDrag ? _end : null,
              child: SizedBox(
                height: 36,
                width: double.infinity,
                child: Align(
                  alignment: const Alignment(0, 0.15),
                  child: Container(
                    width: 176,
                    height: 5,
                    decoration: BoxDecoration(color: widget.handleColor, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ),
            widget.child,
          ],
        ),
      ),
    );
  }
}
