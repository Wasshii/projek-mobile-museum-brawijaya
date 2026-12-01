import 'package:flutter/material.dart';

/// Jenis ikon bar bawah (Home, Profil, Chat AI).
enum NavIconKind { home, profile, chat }

/// Ikon bar bawah yang digambar sendiri (garis putih membulat) sesuai desain.
/// Tanpa aset gambar dan tanpa paket tambahan: hanya `CustomPainter` yang digambar sekali.
class NavIcon extends StatelessWidget {
  const NavIcon({super.key, required this.kind, this.color = Colors.white, this.size = 32});

  final NavIconKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _NavIconPainter(kind, color));
}

class _NavIconPainter extends CustomPainter {
  const _NavIconPainter(this.kind, this.color);

  final NavIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    double v(double n) => n * s; // koordinat 0..1 -> piksel
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    switch (kind) {
      case NavIconKind.home:
        // Rumah beratap lancip, badan membulat, dengan garis kecil di tengah.
        final house = Path()
          ..moveTo(v(.12), v(.46))
          ..lineTo(v(.43), v(.15))
          ..quadraticBezierTo(v(.5), v(.08), v(.57), v(.15))
          ..lineTo(v(.88), v(.46))
          ..lineTo(v(.88), v(.76))
          ..quadraticBezierTo(v(.88), v(.9), v(.74), v(.9))
          ..lineTo(v(.26), v(.9))
          ..quadraticBezierTo(v(.12), v(.9), v(.12), v(.76))
          ..close();
        canvas.drawPath(house, paint);
        canvas.drawLine(Offset(v(.38), v(.66)), Offset(v(.62), v(.66)), paint);
      case NavIconKind.profile:
        // Kepala (lingkaran) + bahu (lengkung terbuka).
        canvas.drawCircle(Offset(v(.5), v(.3)), v(.17), paint);
        final shoulders = Path()
          ..moveTo(v(.2), v(.9))
          ..lineTo(v(.2), v(.82))
          ..quadraticBezierTo(v(.2), v(.6), v(.5), v(.6))
          ..quadraticBezierTo(v(.8), v(.6), v(.8), v(.82))
          ..lineTo(v(.8), v(.9));
        canvas.drawPath(shoulders, paint);
      case NavIconKind.chat:
        // Gelembung pesan membulat dengan ekor di kanan bawah + dua "mata" tegak (ikon AI).
        final bubble = Path()
          ..moveTo(v(.32), v(.12))
          ..lineTo(v(.68), v(.12))
          ..quadraticBezierTo(v(.88), v(.12), v(.88), v(.32))
          ..lineTo(v(.88), v(.52))
          ..quadraticBezierTo(v(.88), v(.72), v(.68), v(.72))
          ..lineTo(v(.66), v(.72))
          ..lineTo(v(.66), v(.88))
          ..lineTo(v(.5), v(.72))
          ..lineTo(v(.32), v(.72))
          ..quadraticBezierTo(v(.12), v(.72), v(.12), v(.52))
          ..lineTo(v(.12), v(.32))
          ..quadraticBezierTo(v(.12), v(.12), v(.32), v(.12))
          ..close();
        canvas.drawPath(bubble, paint);
        canvas.drawLine(Offset(v(.38), v(.34)), Offset(v(.38), v(.48)), paint);
        canvas.drawLine(Offset(v(.62), v(.34)), Offset(v(.62), v(.48)), paint);
    }
  }

  @override
  bool shouldRepaint(_NavIconPainter old) => old.kind != kind || old.color != color;
}
