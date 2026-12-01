import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Sapaan "Hola / (nama) / Ada yang bisa dibantu ?" dengan animasi masuk bertahap.
///
/// RINGAN: satu `AnimationController`, tiap baris hanya memudar + naik sedikit (opacity & translate,
/// dikerjakan GPU tanpa layout ulang), total sekitar 1,1 detik. Animasi diputar ulang setiap [play]
/// berubah menjadi true (yaitu setiap tab Chat AI dibuka). Bila pengguna mematikan animasi di
/// pengaturan HP, teks langsung tampil.
class ChatbotGreeting extends StatefulWidget {
  const ChatbotGreeting({super.key, required this.hello, required this.name, required this.help, required this.play});

  final String hello;

  /// Nama akun; kosong = baris nama tidak ditampilkan.
  final String name;
  final String help;

  /// true = tab Chat AI sedang aktif; perubahan false -> true memutar animasi dari awal.
  final bool play;

  @override
  State<ChatbotGreeting> createState() => _ChatbotGreetingState();
}

class _ChatbotGreetingState extends State<ChatbotGreeting> with SingleTickerProviderStateMixin {
  static const Duration _total = Duration(milliseconds: 1150);
  static const double _step = 0.2; // jeda antar baris (pecahan dari total)
  static const double _span = 0.55; // lama gerak tiap baris

  late final AnimationController _c = AnimationController(vsync: this, duration: _total);
  late final List<CurvedAnimation> _fades = [
    for (var i = 0; i < 3; i++)
      CurvedAnimation(parent: _c, curve: Interval(i * _step, i * _step + _span, curve: Curves.easeOutCubic)),
  ];
  late final List<Animation<Offset>> _slides = [
    for (final f in _fades) Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(f),
  ];
  late final TextStyle _big = AppTextStyles.dash(size: 32, weight: FontWeight.w800, color: Colors.white, height: 1.25);
  late final TextStyle _dim = _big.copyWith(color: Colors.white.withValues(alpha: 0.55));

  bool _reduceMotion = false;
  bool _started = false;

  void _start() {
    if (_reduceMotion) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      if (widget.play) _start();
    }
  }

  @override
  void didUpdateWidget(ChatbotGreeting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      // Ditunda ke akhir frame: jangan memulai animasi di tengah proses build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _start();
      });
    }
  }

  @override
  void dispose() {
    for (final f in _fades) {
      f.dispose();
    }
    _c.dispose();
    super.dispose();
  }

  Widget _line(int i, String text, TextStyle style, {int maxLines = 3}) => FadeTransition(
        opacity: _fades[i],
        child: SlideTransition(
          position: _slides[i],
          child: Text(text, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: style),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(0, widget.hello, _big, maxLines: 1),
          if (widget.name.isNotEmpty) _line(1, widget.name, _dim, maxLines: 2),
          _line(2, widget.help, _big),
        ],
      ),
    );
  }
}
