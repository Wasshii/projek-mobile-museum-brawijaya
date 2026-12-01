import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/network/api_config.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/feedback_view_model.dart';

const Color kFbBg = Color(0xFFEEEEEE);
const Color kFbGreen = Color(0xFFAEC62C);
const Color kFbGrey = Color(0xFF858585);
const Color kFbBlue = Color(0xFF1A56FF);
const Color kFbRed = Color(0xFFFF0000);

/// Foto ulasan: dari server (path "/uploads/...") atau file yang baru dipilih di HP
/// (di web berupa alamat blob dari browser).
ImageProvider feedbackImageProvider(String path) {
  if (isRemotePhoto(path)) return NetworkImage('${ApiConfig.baseUrl}$path');
  return kIsWeb ? NetworkImage(path) : FileImage(File(path));
}

/// 10 / 12 / 2025
String formatSlashDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';

/// Judul halaman dengan panah kembali di kiri (seperti halaman lain).
class FeedbackHeader extends StatelessWidget {
  const FeedbackHeader({super.key, required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 0),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onBack,
                child: const Padding(
                  padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                  child: Icon(Icons.arrow_back_ios_new_rounded,
                      size: 22, color: Colors.black),
                ),
              ),
            ),
            Text(title,
                style: AppTextStyles.dash(size: 24, weight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

/// Foto kecil pertama + angka "n / 3". Bila foto lebih dari satu, foto pertama diberi "+N".
/// Diketuk -> membuka penampil foto.
class FeedbackPhotoStrip extends StatelessWidget {
  const FeedbackPhotoStrip(
      {super.key,
      required this.photos,
      required this.onTap,
      this.counterAtEnd = true});
  final List<String> photos;
  final VoidCallback onTap;

  /// true = angka di ujung kanan (form); false = angka tepat di samping foto (halaman terkirim / detail).
  final bool counterAtEnd;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox(height: 50);
    final counter = Text('${photos.length} / ${FeedbackViewModel.maxPhotos}',
        style: AppTextStyles.dash(
            size: counterAtEnd ? 18 : 13,
            weight: FontWeight.w400,
            color: counterAtEnd ? kFbGrey : Colors.black));
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 50,
              height: 50,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                      image: feedbackImageProvider(photos.first),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: Color(0xFFBDBDBD))),
                  if (photos.length > 1) ...[
                    ColoredBox(color: Colors.black.withValues(alpha: 0.28)),
                    Center(
                        child: Text('+${photos.length - 1}',
                            style: AppTextStyles.dash(
                                size: 13,
                                weight: FontWeight.w500,
                                color: Colors.white))),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (counterAtEnd) const Spacer() else const SizedBox(width: 22),
        counter,
        if (counterAtEnd) const SizedBox(width: 6),
      ],
    );
  }
}

/// Kartu putih membulat besar yang dipakai di halaman Feedback.
class FeedbackCard extends StatelessWidget {
  const FeedbackCard(
      {super.key,
      required this.child,
      this.radius = 60,
      this.padding = const EdgeInsets.fromLTRB(40, 36, 30, 28),
      this.borderColor});
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Colors.transparent, width: 3),
      ),
      child: child,
    );
  }
}

/// Tombol lonjong penuh lebar (Kirim / Edit / Back).
class FeedbackPillButton extends StatelessWidget {
  const FeedbackPillButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.color = Colors.black,
      this.loading = false});
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: loading ? null : onTap,
      child: Container(
        height: 56,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(28)),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white))
            : Text(label,
                style: AppTextStyles.dash(
                    size: 15, weight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}

/// Teks panjang yang bisa digulir dengan penunjuk tipis di kanan (seperti pada desain).
class FeedbackScrollText extends StatefulWidget {
  const FeedbackScrollText({super.key, required this.text, this.height = 150});
  final String text;
  final double height;

  @override
  State<FeedbackScrollText> createState() => _FeedbackScrollTextState();
}

class _FeedbackScrollTextState extends State<FeedbackScrollText> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: ScrollbarTheme(
        data: const ScrollbarThemeData(
          thumbColor: WidgetStatePropertyAll(Color(0xFFE6E6E6)),
          thickness: WidgetStatePropertyAll(6),
          radius: Radius.circular(3),
        ), 
        child: Scrollbar(
          controller: _controller,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _controller,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(right: 22),
            child: Text(widget.text,
                style: AppTextStyles.dash(
                    size: 12,
                    weight: FontWeight.w400,
                    color: kFbGrey,
                    height: 1.45)),
          ),
        ),
      ),
    );
  }
}
