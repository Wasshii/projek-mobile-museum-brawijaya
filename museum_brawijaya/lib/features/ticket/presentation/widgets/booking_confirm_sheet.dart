import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';

/// Ringkasan pesanan: latar blur + lembar putih naik dari bawah.
/// Mengembalikan true jika user menekan Confirm.
Future<bool?> showBookingConfirm(
  BuildContext context, {
  required String type,
  required int count,
  required String payment,
  required String total,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'close',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, anim, _) => _ConfirmOverlay(anim: anim, type: type, count: count, payment: payment, total: total),
  );
}

class _ConfirmOverlay extends ConsumerWidget {
  const _ConfirmOverlay({required this.anim, required this.type, required this.count, required this.payment, required this.total});
  final Animation<double> anim;
  final String type;
  final int count;
  final String payment;
  final String total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final bottom = MediaQuery.of(context).padding.bottom;

    TextStyle value() => GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black, height: 1.3);
    final dark = AppTextStyles.dash(size: 15, weight: FontWeight.w500);

    Widget group(String label, TextStyle labelStyle, String val) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(label, style: labelStyle), const SizedBox(height: 2), Text(val, style: value())],
          ),
        );

    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: anim,
        builder: (ctx, _) {
          final t = Curves.easeOut.transform(anim.value);
          final slide = Curves.easeOutCubic.transform(anim.value);
          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12 * t, sigmaY: 12 * t),
                    child: Container(color: Color.fromRGBO(0, 0, 0, 0.45 * t)),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionalTranslation(
                  translation: Offset(0, 1 - slide),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(36, 28, 36, 36 + bottom),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(60)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.arrow_back_rounded, size: 24, color: Colors.black),
                              const SizedBox(width: 16),
                              Text(lc.t('confirm_back'), style: AppTextStyles.dash(size: 16, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        group(lc.t('ticket_type'), AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: const Color(0xFF858585)), type),
                        group(lc.t('total_orders'), AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: const Color(0xFF858585)), '$count'),
                        group(lc.t('pay_label'), dark, payment),
                        group('${lc.t('total_payment')} :', dark, total),
                        const SizedBox(height: 14),
                        Center(
                          child: SizedBox(
                            width: 190,
                            child: BlackButton(label: lc.t('confirm'), onTap: () => Navigator.of(ctx).pop(true), textStyle: AppTextStyles.body()),
                          ),
                        ),
                      ],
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
