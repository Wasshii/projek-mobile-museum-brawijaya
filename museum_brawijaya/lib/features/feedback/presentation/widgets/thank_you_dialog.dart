import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Pop up "Thank You": latar blur, kartu gelap muncul membesar halus.
Future<void> showThankYouDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'thank-you',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (ctx, anim, _) => _ThankYou(anim: anim),
  );
}

class _ThankYou extends ConsumerWidget {
  const _ThankYou({required this.anim});
  final Animation<double> anim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: anim,
        builder: (ctx, _) {
          final t = Curves.easeOut.transform(anim.value);
          return Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12 * t, sigmaY: 12 * t),
                  child: Container(color: Color.fromRGBO(0, 0, 0, 0.4 * t)),
                ),
              ),
              Center(
                child: Opacity(
                  opacity: t,
                  child: Transform.scale(
                    scale: 0.92 + 0.08 * Curves.easeOutBack.transform(anim.value.clamp(0.0, 1.0)),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 27),
                      padding: const EdgeInsets.fromLTRB(40, 60, 40, 60),
                      decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(56)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Lingkaran centang (muncul membesar)
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.4, end: 1),
                            duration: const Duration(milliseconds: 550),
                            curve: Curves.easeOutBack,
                            builder: (_, v, child) => Transform.scale(scale: v, child: child),
                            child: Container(
                              width: 175,
                              height: 175,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(color: Color(0xFF666666), shape: BoxShape.circle),
                              child: Container(
                                width: 130,
                                height: 130,
                                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 84),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(lc.t('fb_thanks'), style: AppTextStyles.dash(size: 26, color: Colors.white)),
                          const SizedBox(height: 20),
                          Text(
                            lc.t('fb_thanks_msg'),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(size: 14.5, color: Colors.white, weight: FontWeight.w500).copyWith(height: 1.35),
                          ),
                          const SizedBox(height: 28),
                          GestureDetector(
                            onTap: () => Navigator.of(ctx).pop(),
                            child: Container(
                              height: 56,
                              width: double.infinity,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                              child: Text(lc.t('fb_close'), style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
