import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/language_sheet.dart';
import 'package:museum_brawijaya/core/widgets/step_header.dart';
import 'package:museum_brawijaya/core/widgets/top_toast.dart';
import 'package:museum_brawijaya/features/onboarding/presentation/widgets/collage_header.dart';

/// Landing 2 (Welcome), Landing 3 (Pilih Bahasa), Landing 4 (Siapkan Akun).
/// Kolase di atas statis; yang bergerak hanya indikator, isi teks, dan tombol.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.initialPage = 0, this.accountDeleted = false, this.addAccount = false});
  final int initialPage; // 2 = langsung ke pilihan Login / Sign Up

  /// true = akun baru saja dihapus: pop up "Akun Telah Dihapus" turun dari atas selama 5 detik.
  final bool accountDeleted;

  /// true = dibuka dari "Tambahkan Akun" (Profil): tombol kembali menutup halaman ini.
  final bool addAccount;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late int _page = widget.initialPage; // 0 = welcome, 1 = bahasa, 2 = akun

  /// Lama pop up "Akun Telah Dihapus" tampil sebelum naik lagi (bisa ditutup lebih cepat dengan digeser ke kanan).
  static const Duration _toastStay = Duration(seconds: 5);

  // Ditetapkan SEKALI saat halaman dibuat. Jangan dibaca ulang dari widget.initialPage: saat halaman Login /
  // Sign Up dibuka lalu ditutup, router membangun ulang halaman ini tanpa `?page=2` (State-nya tetap dipakai).
  late final bool _showSteps = widget.addAccount || widget.initialPage != 2;

  bool _toastOn = false;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    if (widget.accountDeleted) {
      // Tunggu perpindahan halaman (fade 600 ms) selesai, baru pop up turun.
      _toastTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() => _toastOn = true);
        _toastTimer = Timer(_toastStay, () {
          if (mounted) setState(() => _toastOn = false);
        });
      });
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      setState(() {
        _page++;
      });
    }
  }

  void _back() {
    // Dari "Tambahkan Akun": batal -> kembali ke tab Profil (akun lama masih aktif).
    if (widget.addAccount && _page == 2) {
      context.go(AppRoutes.dashboard, extra: AppRoutes.openProfileTab);
      return;
    }
    if (_page > 0) {
      setState(() {
        _page--;
      });
    }
  }

  /// Isi halaman baru naik dari bawah ke atas (+ fade); isi lama hanya memudar.
  /// Panah kembali & garis indikator ada di luar sini, jadi tetap diam di atas.
  Widget _riseIn(Widget child, Animation<double> anim, Key currentKey) {
    if (child.key != currentKey) return FadeTransition(opacity: anim, child: child);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    );
  }

  // Tujuan tiap tombol berbeda:
  // Dari "Tambahkan Akun": `?page=2` + extra membuat tombol kembali di Login / Sign Up
  // mengarah ke pilihan Login / Sign Up ini lagi (bukan ke halaman Welcome).
  void _goLogin() => widget.addAccount
      ? context.go('${AppRoutes.login}?page=2', extra: AppRoutes.addAccountFlow)
      : context.go(AppRoutes.login);
  void _goSignUp() => widget.addAccount
      ? context.go('${AppRoutes.signUpName}?page=2', extra: AppRoutes.addAccountFlow)
      : context.go(AppRoutes.signUpName);

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final h = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: !(widget.addAccount && _page == 2),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(); // tombol back sistem di mode Tambahkan Akun
      },
      child: Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, height: h * 0.62, child: const CollageHeader()),
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Garis langkah + panah kembali disembunyikan bila halaman ini dibuka langsung
                    // (setelah Log Out / akun dihapus / aplikasi dibuka lagi): tidak ada langkah sebelumnya,
                    // dan tombol kembali HP keluar dari aplikasi. Tetap tampil di pengantar pertama dan "Tambahkan Akun".
                    if (_showSteps) ...[
                      StepHeader(count: 3, active: _page, showBack: _page > 0, onBack: _back),
                      const SizedBox(height: 28),
                    ],
                    SizedBox(
                      height: 200,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, anim) => _riseIn(child, anim, ValueKey(_page)),
                        child: switch (_page) {
                          0 => _TextContent(key: const ValueKey(0), title: lc.t('welcome_title'), sub: lc.t('welcome_sub')),
                          1 => _LanguageContent(key: const ValueKey(1), lc: lc),
                          _ => _TextContent(key: const ValueKey(2), title: lc.t('account_title'), sub: lc.t('account_sub')),
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, anim) => _riseIn(child, anim, ValueKey('btn$_page')),
                      child: _page < 2
                          ? BlackButton(key: ValueKey('btn$_page'), label: lc.t('next'), onTap: _next, textStyle: AppTextStyles.body())
                          : Row(
                              key: ValueKey('btn$_page'),
                              children: [
                                Expanded(child: BlackButton(label: lc.t('login'), onTap: _goLogin, textStyle: AppTextStyles.body())),
                                const SizedBox(width: 20),
                                Expanded(child: BlackButton(label: lc.t('signup'), onTap: _goSignUp, textStyle: AppTextStyles.body())),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          TopToast(visible: _toastOn, message: lc.t('account_deleted')),
        ],
      ),
      ),
    );
  }
}

class _TextContent extends StatelessWidget {
  const _TextContent({super.key, required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, textAlign: TextAlign.center, style: AppTextStyles.title()),
        const SizedBox(height: 16),
        Text(sub, textAlign: TextAlign.center, style: AppTextStyles.body()),
      ],
    );
  }
}

class _LanguageContent extends StatelessWidget {
  const _LanguageContent({super.key, required this.lc});
  final AppLocalizer lc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(lc.t('lang_title'), textAlign: TextAlign.center, style: AppTextStyles.title()),
        const SizedBox(height: 22),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showLanguageSheet(context, lc.lang),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizer.nameOf(lc.lang),
                    style: AppTextStyles.body(size: 18, color: Colors.black, weight: FontWeight.w500)),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
