import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// FILE PENGGANTI DARURAT. Pakai file ASLI Anda bila masih ada.
/// Menampilkan kode akses pesanan (bisa disalin) beserta masa berlakunya.
Future<void> showAccessCodeDialog(BuildContext context, Order order) =>
    showBlurDialog<void>(context, (anim) => _AccessCodeDialog(anim: anim, order: order));

class _AccessCodeDialog extends ConsumerStatefulWidget {
  const _AccessCodeDialog({required this.anim, required this.order});
  final Animation<double> anim;
  final Order order;

  @override
  ConsumerState<_AccessCodeDialog> createState() => _AccessCodeDialogState();
}

class _AccessCodeDialogState extends ConsumerState<_AccessCodeDialog> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.order.accessCode));
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return BlurFrame(
      anim: widget.anim,
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(48)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(lc.t('ac_label'), style: AppTextStyles.body(size: 20, color: Colors.black, weight: FontWeight.w800)),
            const SizedBox(height: 22),
            GestureDetector(
              onTap: _copy,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(color: const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(18)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(widget.order.accessCode,
                          style: AppTextStyles.dash(size: 22, weight: FontWeight.w700).copyWith(letterSpacing: 1.5)),
                    ),
                    const SizedBox(width: 12),
                    Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 22, color: Colors.black),
                  ],
                ),
              ),
            ),
            if (_copied) ...[
              const SizedBox(height: 8),
              Text(lc.t('copied'), style: AppTextStyles.body(size: 12.5, color: const Color(0xFF2E7D32), weight: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            Text(lc.t('ac_msg'), textAlign: TextAlign.center, style: AppTextStyles.body(size: 14, color: Colors.black, weight: FontWeight.w500)),
            const SizedBox(height: 10),
            Text(lc.t('ac_valid'), textAlign: TextAlign.center, style: AppTextStyles.body(size: 12.5, color: const Color(0xFF858585))),
            const SizedBox(height: 26),
            SizedBox(
              width: 170,
              child: BlackButton(label: lc.t('fb_close'), onTap: () => Navigator.of(context).pop(), textStyle: AppTextStyles.body()),
            ),
          ],
        ),
      ),
    );
  }
}
