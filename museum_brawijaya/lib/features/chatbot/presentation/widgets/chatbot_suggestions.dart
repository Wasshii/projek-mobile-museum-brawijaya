import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Daftar pil saran pertanyaan. Mengetuk satu pil langsung mengirim pertanyaan itu.
class ChatbotSuggestions extends StatelessWidget {
  const ChatbotSuggestions({super.key, required this.items, required this.onPick, this.padding = const EdgeInsets.symmetric(horizontal: 31)});

  final List<String> items;
  final ValueChanged<String> onPick;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.68;
    final shown = items.take(3).toList(growable: false);
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(height: 13),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(shown[i]),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth, minHeight: 47),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 8, 20, 8),
                  decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(26)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(shown[i], style: AppTextStyles.dash(size: 12.5, weight: FontWeight.w500, color: Colors.white))),
                      const SizedBox(width: 20),
                      const Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Menampilkan / menyembunyikan [child] dengan memudar + BLUR.
/// - [visible] -> false: blur membesar sambil memudar ("blur masuk"), lalu tidak ikut tata letak.
/// - [visible] -> true : blur mengecil sambil muncul ("blur keluar").
///
/// RINGAN: filter blur hanya dipasang selama animasi (sekitar 0,35 detik); saat tampil penuh atau
/// tersembunyi, widget biasa tanpa filter.
class ChatbotBlurFade extends StatefulWidget {
  const ChatbotBlurFade({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  State<ChatbotBlurFade> createState() => _ChatbotBlurFadeState();
}

class _ChatbotBlurFadeState extends State<ChatbotBlurFade> with SingleTickerProviderStateMixin {
  static const double _maxSigma = 10;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    value: widget.visible ? 1 : 0,
  );
  late final CurvedAnimation _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

  @override
  void didUpdateWidget(ChatbotBlurFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = widget.visible ? 1 : 0;
    } else {
      widget.visible ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final v = _curve.value;
        if (v <= 0.001) return const SizedBox.shrink(); // tersembunyi: tanpa tata letak & tanpa filter
        if (v >= 0.999) return IgnorePointer(ignoring: !widget.visible, child: child);
        final sigma = (1 - v) * _maxSigma;
        return IgnorePointer(
          ignoring: !widget.visible,
          child: Opacity(
            opacity: v,
            child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal), child: child),
          ),
        );
      },
    );
  }
}
