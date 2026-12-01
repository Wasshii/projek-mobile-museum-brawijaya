import 'package:flutter/material.dart';

/// Latar halaman Chat AI: hitam dengan cahaya merah (kiri atas), oranye (kanan atas), hijau (kiri tengah).
///
/// RINGAN: tiga gradien radial yang digambar SEKALI dalam satu `CustomPaint` (tanpa blur / `BackdropFilter`,
/// tanpa animasi). Bungkus dengan `RepaintBoundary` di pemanggil supaya hasilnya di-cache GPU
/// dan tidak digambar ulang saat keyboard / animasi lain berjalan.
class ChatbotBackground extends StatelessWidget {
  const ChatbotBackground({super.key});

  @override
  Widget build(BuildContext context) => const CustomPaint(painter: _GlowPainter(), child: SizedBox.expand());
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter();

  static const Color _red = Color(0xFFD40000);
  static const Color _orange = Color(0xFFFFB000);
  static const Color _green = Color(0xFF2FD000);

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = Colors.black);
    _glow(canvas, area, Offset(size.width * 0.02, 0), size.width * 0.75, _red);
    _glow(canvas, area, Offset(size.width * 0.95, size.height * 0.02), size.width * 0.8, _orange);
    _glow(canvas, area, Offset(0, size.height * 0.33), size.width * 0.62, _green);
  }

  void _glow(Canvas canvas, Rect area, Offset center, double radius, Color color) {
    final shader = RadialGradient(
      colors: [color, color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
      stops: const [0, 0.45, 1],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(area, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) => false;
}
