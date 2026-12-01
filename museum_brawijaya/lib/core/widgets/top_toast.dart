import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Pop up persegi panjang gelap berisi teks + centang hijau.
/// Turun dari atas saat [visible] = true, naik lagi saat false.
/// Bisa digeser ke kanan untuk menutupnya ([onDismiss] dipanggil).
/// Letakkan sebagai anak langsung dari sebuah Stack.
class TopToast extends StatefulWidget {
  const TopToast({super.key, required this.visible, required this.message, this.onDismiss});
  final bool visible;
  final String message;
  final VoidCallback? onDismiss;

  @override
  State<TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<TopToast> {
  double _dx = 0; // jarak geser jari ke kanan
  bool _dragging = false;
  bool _swiped = false; // sudah digeser keluar

  @override
  void didUpdateWidget(covariant TopToast old) {
    super.didUpdateWidget(old);
    // muncul lagi → reset posisi
    if (!old.visible && widget.visible) {
      _dx = 0;
      _swiped = false;
      _dragging = false;
    }
  }

  Offset get _slide {
    if (_swiped) return const Offset(1.5, 0); // keluar ke kanan
    return widget.visible ? Offset.zero : const Offset(0, -2.8); // naik ke atas
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.visible && !_swiped;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: IgnorePointer(
          ignoring: !shown,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: AnimatedSlide(
              offset: _slide,
              duration: Duration(milliseconds: _dragging ? 0 : 380),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: GestureDetector(
                  onHorizontalDragStart: (_) => setState(() => _dragging = true),
                  onHorizontalDragUpdate: (d) => setState(() => _dx = (_dx + d.delta.dx).clamp(0.0, 400.0)),
                  onHorizontalDragEnd: (d) {
                    final fling = (d.primaryVelocity ?? 0) > 500;
                    if (_dx > 70 || fling) {
                      setState(() {
                        _dragging = false;
                        _swiped = true;
                      });
                      widget.onDismiss?.call();
                    } else {
                      setState(() {
                        _dragging = false;
                        _dx = 0;
                      });
                    }
                  },
                  child: Transform.translate(
                    offset: Offset(_dx, 0),
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          Expanded(child: Text(widget.message, style: AppTextStyles.dash(size: 14, weight: FontWeight.w500, color: Colors.white))),
                          const Icon(Icons.check_circle_outline_rounded, size: 26, color: Color(0xFF2BE000)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
