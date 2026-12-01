import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Landing 1: logo + nama, animasi ringan, otomatis lanjut setelah 5 detik.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _entry =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  late final Animation<double> _fade = CurvedAnimation(parent: _entry, curve: Curves.easeOut);
  late final Animation<double> _scale =
      Tween<double>(begin: 0.8, end: 1).animate(CurvedAnimation(parent: _entry, curve: Curves.easeOutBack));
  late final Animation<Offset> _textSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
      .animate(CurvedAnimation(parent: _entry, curve: const Interval(0.4, 1, curve: Curves.easeOut)));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // setelah animasi masuk selesai, logo "bernapas" pelan
    _entry.addStatusListener((s) {
      if (s == AnimationStatus.completed) _pulse.repeat(reverse: true);
    });
    _timer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      // Sudah masuk (sesi tersimpan) -> langsung ke dashboard.
      // Pernah masuk di HP ini tapi sudah Log Out / akun dihapus -> langsung ke pilihan Login / Sign Up.
      // Baru pertama kali memakai aplikasi -> pengantar lengkap (Welcome, Pilih Bahasa, lalu akun).
      final container = ProviderScope.containerOf(context);
      final loggedIn = container.read(authViewModelProvider) != null;
      final onboarded = container.read(initialSessionProvider).onboarded;
      context.go(loggedIn
          ? AppRoutes.dashboard
          : onboarded
              ? AppRoutes.onboardingChooser
              : AppRoutes.onboarding); // transisi fade di core/router/app_router.dart
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _entry.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scale,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1, end: 1.05)
                      .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
                  child: const Icon(Icons.account_balance, size: 110, color: Colors.black),
                ),
              ),
              const SizedBox(height: 40),
              SlideTransition(
                position: _textSlide,
                child: Text(
                  'Museum\nBrawijaya',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
