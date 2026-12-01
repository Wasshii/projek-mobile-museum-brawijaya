import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Menampilkan pop up bergaya aplikasi: latar blur + kartu di tengah yang
/// muncul membesar halus. [builder] menerima animasi masuk untuk [BlurFrame].
Future<T?> showBlurDialog<T>(BuildContext context, Widget Function(Animation<double> anim) builder) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'dialog',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (ctx, anim, _) => builder(anim),
  );
}

/// Latar blur + kartu di tengah yang muncul membesar halus.
class BlurFrame extends StatelessWidget {
  const BlurFrame({super.key, required this.anim, required this.child, this.margin = 48, this.overlays = const []});
  final Animation<double> anim;
  final Widget child;
  final double margin;
  final List<Widget> overlays; // mis. TopToast

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: anim,
        builder: (ctx, _) {
          final t = Curves.easeOut.transform(anim.value);
          final s = 0.92 + 0.08 * Curves.easeOutBack.transform(anim.value.clamp(0.0, 1.0));
          return Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12 * t, sigmaY: 12 * t),
                  child: Container(color: Color.fromRGBO(0, 0, 0, 0.45 * t)),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottom),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Opacity(
                        opacity: t,
                        child: Transform.scale(
                          scale: s,
                          child: Padding(padding: EdgeInsets.symmetric(horizontal: margin), child: child),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ...overlays,
            ],
          );
        },
      ),
    );
  }
}

/// Tombol putih bulat (dipakai di atas kartu gelap).
class WhitePillButton extends StatelessWidget {
  const WhitePillButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
        child: Text(label, style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w700)),
      ),
    );
  }
}
