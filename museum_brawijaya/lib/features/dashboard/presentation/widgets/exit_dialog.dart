import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';

/// Pop up "Apakah Anda Ingin Keluar Aplikasi?" dari menu samping.
/// Mengembalikan true bila pengguna memilih "Keluar", false bila "Tidak" (atau tombol kembali sistem).
Future<bool> showExitDialog(BuildContext context) async {
  final result = await showBlurDialog<bool>(context, (anim) => _ExitDialog(anim: anim));
  return result ?? false;
}

class _ExitDialog extends ConsumerWidget {
  const _ExitDialog({required this.anim});
  final Animation<double> anim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(false); // tombol kembali sistem = "Tidak"
      },
      child: BlurFrame(
        anim: anim,
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 42, 28, 40),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(60)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.logout_rounded, size: 68, color: Colors.black),
              const SizedBox(height: 24),
              Text(
                lc.t('exit_title'),
                textAlign: TextAlign.center,
                style: AppTextStyles.dash(size: 19, weight: FontWeight.w800, color: Colors.black, height: 1.3),
              ),
              const SizedBox(height: 30),
              _Pill(label: lc.t('exit_no'), color: Colors.black, onTap: () => Navigator.of(context).pop(false)),
              const SizedBox(height: 22),
              _Pill(label: lc.t('exit_yes'), color: const Color(0xFFFF0000), onTap: () => Navigator.of(context).pop(true)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, required this.onTap});
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 47,
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 190),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
        child: Text(label, style: AppTextStyles.dash(size: 14, weight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}
