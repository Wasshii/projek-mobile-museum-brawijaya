import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Pop up pemberitahuan layar penuh: latar menjadi blur gelap, lalu logo centang tergambar dan
/// teks muncul di bawahnya. Menutup sendiri setelah [stay] (3 detik); ketuk area blur untuk melewatinya.
/// Dipakai saat benda sejarah disimpan / dihapus dari simpanan.
Future<void> showBlurNotice(
  BuildContext context,
  String message, {
  Duration stay = const Duration(seconds: 3),
}) {
  Timer? timer;
  final future = showGeneralDialog<void>(
    context: context,
    barrierDismissible: true, // ketuk di mana saja = lewati
    barrierLabel: 'notice',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, anim, secondary) {
      timer ??= Timer(stay, () {
        if (ctx.mounted) Navigator.of(ctx).maybePop();
      });
      return Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(ctx).maybePop(),
          child: _NoticeBody(message: message),
        ),
      );
    },
    transitionBuilder: (ctx, anim, secondary, child) {
      final t = Curves.easeOut.transform(anim.value);
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14 * t, sigmaY: 14 * t),
              child: ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.55 * t)),
            ),
          ),
          FadeTransition(opacity: anim, child: child),
        ],
      );
    },
  );
  future.whenComplete(() => timer?.cancel());
  return future;
}

class _NoticeBody extends StatelessWidget {
  const _NoticeBody({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => CustomPaint(size: const Size(104, 78), painter: _CheckPainter(v)),
          ),
          const SizedBox(height: 26),
          Text(message, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 18, weight: FontWeight.w500, color: Colors.white)),
        ],
      ),
    );
  }
}

/// Menggambar centang bertahap (progress 0 -> 1).
class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.52)
      ..lineTo(size.width * 0.36, size.height)
      ..lineTo(size.width, 0);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
