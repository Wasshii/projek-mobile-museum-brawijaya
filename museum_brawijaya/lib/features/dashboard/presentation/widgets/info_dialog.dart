import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';

/// Informasi (muncul setelah daftar akun)
Future<void> showInfoDialog(BuildContext context) => showBlurDialog<void>(context, (anim) => _InfoDialog(anim: anim));

class _InfoDialog extends ConsumerStatefulWidget {
  const _InfoDialog({required this.anim});
  final Animation<double> anim;

  @override
  ConsumerState<_InfoDialog> createState() => _InfoDialogState();
}

class _InfoDialogState extends ConsumerState<_InfoDialog> {
  /// Tombol Close baru bisa diklik setelah hitung mundur ini selesai (detik).
  static const int waitSeconds = 5;

  int _left = waitSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final waiting = _left > 0;

    return PopScope(
      canPop: !waiting, // selama hitung mundur, tombol back sistem tidak menutup dialog
      child: BlurFrame(
        anim: widget.anim,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 36),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(60)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lc.t('info_title'), style: AppTextStyles.body(size: 22, color: Colors.black, weight: FontWeight.w800)),
              const SizedBox(height: 28),
              Text(
                lc.t('info_msg'),
                textAlign: TextAlign.center,
                style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500).copyWith(height: 1.4),
              ),
              const SizedBox(height: 34),
              SizedBox(
                width: 190,
                child: BlackButton(
                  // "Close ( 5 )" abu-abu selama hitung mundur, lalu "Close" hitam
                  label: waiting ? '${lc.t('fb_close')} ( $_left )' : lc.t('fb_close'),
                  color: waiting ? const Color(0xFF7A7A7A) : Colors.black,
                  onTap: waiting ? () {} : () => Navigator.of(context).pop(),
                  textStyle: AppTextStyles.body(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
