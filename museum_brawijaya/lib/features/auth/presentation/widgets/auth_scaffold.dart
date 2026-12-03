import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/step_header.dart';

/// Kerangka halaman form Sign Up / Login: panah kembali + garis langkah (Sign Up 4 garis, Login 2 garis),
/// judul, sub judul, isi (child), dan tombol hitam di bawah. Bisa di-scroll saat keyboard muncul.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.buttonLabel,
    required this.onNext,
    this.showBack = true,
    this.stepCount = 4,
    this.backgroundColor = Colors.white,
    this.buttonLoading = false,
  });

  final int step; // garis yang aktif (0 sampai stepCount - 1)
  final int stepCount; // jumlah garis: Sign Up = 4, Login = 2
  final Color backgroundColor; // putih (Sign Up / Login); abu-abu di halaman Profil
  final String title;
  final Widget Function(TextStyle style) subtitle;
  final Widget child;
  final String buttonLabel;
  final VoidCallback onNext;
  final bool showBack; // false = panah kembali disembunyikan
  final bool buttonLoading; // true = tombol menampilkan animasi memuat dan tidak bisa diketuk

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        StepHeader(count: stepCount, active: step, showBack: showBack, onBack: () => context.pop()),
                        const SizedBox(height: 44),
                        Text(title, style: AppTextStyles.title()),
                        const SizedBox(height: 12),
                        subtitle(AppTextStyles.body(size: 14)),
                        const SizedBox(height: 26),
                        child,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                BlackButton(label: buttonLabel, onTap: onNext, textStyle: AppTextStyles.body(), loading: buttonLoading),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
