import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';
import 'package:museum_brawijaya/core/widgets/top_toast.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

const Color _green = Color(0xFF2BE000);

/// Kode Akses tiket (dengan tombol salin).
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
  static const int copiedSeconds = 3; // ← lama ikon centang & pop up "Kode Telah Disalin"

  Timer? _timer;
  bool _copied = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.order.accessCode));
    if (!mounted) return;
    _timer?.cancel(); // klik lagi → hitung 3 detik dari awal
    setState(() => _copied = true);
    _timer = Timer(const Duration(seconds: copiedSeconds), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return BlurFrame(
      anim: widget.anim,
      margin: 27,
      overlays: [TopToast(visible: _copied, message: lc.t('copied'))],
      child: Container(
        padding: const EdgeInsets.fromLTRB(40, 36, 40, 40),
        decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(56)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lc.t('ac_label'), style: AppTextStyles.dash(size: 15, weight: FontWeight.w600, color: const Color(0xFFA0A0A0))),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(widget.order.accessCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.dash(size: 21, weight: FontWeight.w600, color: Colors.white)),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _copy,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: FadeTransition(opacity: anim, child: child)),
                      child: _copied
                          ? const Icon(Icons.check_circle_outline_rounded, key: ValueKey('done'), size: 26, color: _green)
                          : const Icon(Icons.content_copy_outlined, key: ValueKey('copy'), size: 24, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(height: 1, color: Colors.white),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: Text(lc.t('ac_msg'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.dash(size: 16, weight: FontWeight.w700, color: Colors.white, height: 1.3)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Text(lc.t('ac_valid'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.dash(size: 11, weight: FontWeight.w500, color: const Color(0xFFBDBDBD), height: 1.35)),
            ),
            const SizedBox(height: 34),
            Center(child: SizedBox(width: 190, child: WhitePillButton(label: lc.t('fb_close'), onTap: () => Navigator.of(context).pop()))),
          ],
        ),
      ),
    );
  }
}
