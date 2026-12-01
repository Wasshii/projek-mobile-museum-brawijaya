import 'package:flutter/material.dart';

/// Kerangka kartu ulasan berbentuk pil abu-abu dengan pita gelap yang bergerak (efek "glossy"),
/// tampil selama daftar ulasan dimuat.
class ReviewsSkeletonList extends StatefulWidget {
  const ReviewsSkeletonList({super.key, this.rows = 7});
  final int rows;

  @override
  State<ReviewsSkeletonList> createState() => _ReviewsSkeletonListState();
}

class _ReviewsSkeletonListState extends State<ReviewsSkeletonList> with SingleTickerProviderStateMixin {
  static const Color _base = Color(0xFFD6D6D6);
  static const Color _band = Color(0xFF9E9E9E);

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = _c.value;
        // pita gelap miring yang bergerak dari kiri ke kanan
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-1.8 + 3.6 * t, -0.6),
            end: Alignment(-0.6 + 3.6 * t, 0.6),
            colors: const [_base, _band, _base],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(rect),
          child: child,
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 16, 36, 0),
        child: Column(
          children: [
            for (var i = 0; i < widget.rows; i++)
              Container(
                height: 63,
                margin: const EdgeInsets.only(bottom: 36),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
              ),
          ],
        ),
      ),
    );
  }
}
