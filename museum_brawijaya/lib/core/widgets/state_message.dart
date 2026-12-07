import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Pesan di tengah halaman untuk keadaan kosong / gagal terhubung: judul tebal, keterangan abu-abu, dan
/// (opsional) tombol pil. STATIS: tanpa animasi, jadi tidak membebani HP dan tidak berulang.
/// [dark] true = untuk latar hitam (Koleksi): teks putih dan tombol putih.
class StateMessage extends StatelessWidget {
  const StateMessage({super.key, required this.title, this.subtitle = '', this.buttonLabel, this.onButton, this.dark = false});

  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : Colors.black;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 20, weight: FontWeight.w800, color: fg, height: 1.25)),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: const Color(0xFF858585), height: 1.3),
              ),
            ],
            if (buttonLabel != null && onButton != null) ...[
              const SizedBox(height: 36),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onButton,
                child: Container(
                  width: 240,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: dark ? Colors.white : Colors.black, borderRadius: BorderRadius.circular(20)),
                  child: Text(buttonLabel!, style: AppTextStyles.dash(size: 13, weight: FontWeight.w700, color: dark ? Colors.black : Colors.white)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
