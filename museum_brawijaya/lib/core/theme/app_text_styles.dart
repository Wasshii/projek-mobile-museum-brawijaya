import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semua gaya teks aplikasi di satu tempat (dulu ada di LanguageController).
/// Dipakai: `AppTextStyles.dash(size: 20)`, `AppTextStyles.body()`, `AppTextStyles.title()`.
class AppTextStyles {
  AppTextStyles._();

  /// Judul besar halaman onboarding / pendaftaran (Montserrat)
  static TextStyle title() =>
      GoogleFonts.montserrat(fontSize: 30, fontWeight: FontWeight.w800, height: 1.25, color: Colors.black);

  /// Teks isi / tombol (Inter)
  static TextStyle body({double size = 15, Color color = const Color(0xFF555555), FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.inter(fontSize: size, color: color, fontWeight: weight, height: 1.5);

  /// Gaya teks dashboard & pemesanan (Plus Jakarta Sans)
  static TextStyle dash({double size = 16, FontWeight weight = FontWeight.w700, Color color = Colors.black, double height = 1.25}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: weight, color: color, height: height);
}
