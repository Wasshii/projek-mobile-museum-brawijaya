import 'package:flutter/material.dart';
/// Daftar foto kolase (assets/images/collage/).
const List<String> kCollagePhotos = [
  'assets/images/collage/foto_1.jpg',
  'assets/images/collage/foto_2.jpg',
  'assets/images/collage/foto_3.jpg',
  'assets/images/collage/foto_4.jpg',
  'assets/images/collage/foto_5.jpg',
  'assets/images/collage/foto_6.jpg',
  'assets/images/collage/foto_7.jpg',
  'assets/images/collage/foto_8.jpg',
  'assets/images/collage/foto_9.jpg',
];

class CollageHeader extends StatelessWidget {
  const CollageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      crossAxisCount: 3,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: [
        for (final path in kCollagePhotos)
          Image.asset(
            path,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFFE0E0E0)),
          ),
      ],
    );
  }
}
