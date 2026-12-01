import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animasi "AI sedang berpikir": tiga bola putih yang bergerak naik-turun bergelombang, terus berulang
/// sampai jawaban tersedia. RINGAN: satu controller, digambar langsung di `CustomPainter`
/// (tidak ada widget yang dibangun ulang tiap frame).
class ChatbotThinkingDots extends StatefulWidget {
  const ChatbotThinkingDots({super.key});

  @override
  State<ChatbotThinkingDots> createState() => _ChatbotThinkingDotsState();
}

class _ChatbotThinkingDotsState extends State<ChatbotThinkingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Bila animasi dimatikan di pengaturan HP, bola diam (tetap tampil sebagai penanda memproses).
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(size: const Size(46, 28), painter: _DotsPainter(_c)),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final base = size.height / 2;
    for (var i = 0; i < 3; i++) {
      final phase = t.value * 2 * math.pi - i * 0.9;
      final wave = math.sin(phase); // -1..1
      final dy = -wave * 6; // naik-turun
      final radius = 3.2 + 0.9 * wave; // sedikit membesar saat di atas
      canvas.drawCircle(Offset(6 + i * 16.0, base + dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}
