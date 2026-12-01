import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';

/// Pop up saat kode akses sudah kedaluwarsa ketika pengguna sedang memakai aplikasi:
/// "Maaf, silakan beli tiket lagi untuk mendapatkan kode akses lagi", dengan tombol Close.
Future<void> showAccessExpiredDialog(BuildContext context) =>
    showBlurDialog<void>(context, (anim) => _ExpiredDialog(anim: anim));

class _ExpiredDialog extends ConsumerWidget {
  const _ExpiredDialog({required this.anim});
  final Animation<double> anim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return PopScope(
      canPop: false, // ditutup lewat tombol Close
      child: BlurFrame(
        anim: anim,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 38, 28, 32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(60)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lc.t('access_expired'),
                textAlign: TextAlign.center,
                style: AppTextStyles.body(size: 16, color: Colors.black, weight: FontWeight.w600),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 190,
                child: BlackButton(label: lc.t('fb_close'), onTap: () => Navigator.of(context).pop(), textStyle: AppTextStyles.body()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
