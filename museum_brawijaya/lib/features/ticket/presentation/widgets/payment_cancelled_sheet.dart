import 'dart:async';

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_sheet.dart';

/// Sheet "Pembayaran Dibatalkan": naik dari bawah (slide + blur, sama seperti sheet pembayaran berhasil),
/// berlatar MERAH dengan ikon silang. Menutup sendiri setelah sekitar 2,3 detik; Future selesai saat sheet
/// tertutup, jadi pemanggil bisa langsung lanjut membuka invoice pembayaran dibatalkan.
Future<void> showPaymentCancelledSheet(BuildContext context, AppLocalizer lc) {
  return showBlurSheet<void>(context, builder: (_) => _CancelledSheet(label: rv2(lc, 'rv2_dt_cancel')));
}

class _CancelledSheet extends StatefulWidget {
  const _CancelledSheet({required this.label});
  final String label;

  @override
  State<_CancelledSheet> createState() => _CancelledSheetState();
}

class _CancelledSheetState extends State<_CancelledSheet> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2300), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // tidak bisa ditutup manual; menutup sendiri
      child: BlurSheet(
        color: const Color(0xFFFF0000),
        handleColor: Colors.white,
        canDrag: false,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 56),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 18),
                const Icon(Icons.close_rounded, size: 96, color: Colors.white),
                const SizedBox(height: 16),
                Text(widget.label, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 24, weight: FontWeight.w700, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
