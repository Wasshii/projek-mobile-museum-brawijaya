import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Pratinjau foto: latar gelap + blur, foto di tengah, ikon silang di pojok kanan atas.
/// Menutup (silang / ketuk di luar foto) kembali ke halaman sebelumnya tanpa mengubah apa pun.
Future<void> showPhotoPreview(BuildContext context, ImageProvider image) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'preview',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, anim, _) => FadeTransition(
      opacity: anim,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(ctx).pop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: const ColoredBox(color: Color(0xB3000000)),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image(image: image, fit: BoxFit.contain),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Icon(Icons.close_rounded, size: 34, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
