import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/widgets/nav_icons.dart';

/// Bar navigasi bawah: Home, Profil, Chat AI.
/// Garis putih bergeser halus ke tab aktif ([current]: 0 = Home, 1 = Profil, 2 = Chat AI).
/// Widget ini hanya tampilan; apa yang terjadi saat ikon diketuk diputuskan pemanggil lewat [onTap].
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current, required this.onTap});

  final int current;
  final ValueChanged<int> onTap;

  /// Tinggi total bar (termasuk jarak atas 12 dan bawah 26).
  static const double height = 118;

  static const Color _dark = Color(0xFF222222);
  static const double _pad = 5.5;
  static const List<NavIconKind> _icons = [NavIconKind.home, NavIconKind.profile, NavIconKind.chat];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(31, 12, 31, 26),
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = (box.maxWidth - _pad * 2) / _icons.length; // lebar tiap ikon
          return Container(
            height: 80,
            decoration: BoxDecoration(color: _dark, borderRadius: BorderRadius.circular(40)),
            child: Stack(
              children: [
                for (int i = 0; i < _icons.length; i++)
                  Positioned(
                    left: _pad + i * slot,
                    top: 0,
                    bottom: 0,
                    width: slot,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: Center(
                        child: AnimatedOpacity(
                          opacity: current == i ? 1 : 0.65,
                          duration: const Duration(milliseconds: 250),
                          child: NavIcon(kind: _icons[i]),
                        ),
                      ),
                    ),
                  ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  left: _pad + current * slot + slot / 2 - 16,
                  bottom: 15,
                  child: Container(width: 32, height: 3, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2))),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// [AppBottomNav] yang menyusut + memudar saat keyboard terbuka (bila [hideWhenKeyboard] true).
/// Membaca keyboard sendiri, jadi hanya widget kecil ini yang dibangun ulang saat keyboard bergerak.
class AppBottomNavSlot extends StatelessWidget {
  const AppBottomNavSlot({super.key, required this.current, required this.onTap, this.hideWhenKeyboard = false});

  final int current;
  final ValueChanged<int> onTap;
  final bool hideWhenKeyboard;

  @override
  Widget build(BuildContext context) {
    final hidden = hideWhenKeyboard && MediaQuery.viewInsetsOf(context).bottom > 0;
    return IgnorePointer(
      ignoring: hidden,
      child: AnimatedOpacity(
        opacity: hidden ? 0 : 1,
        duration: const Duration(milliseconds: 180),
        child: ClipRect(
          child: AnimatedAlign(
            alignment: Alignment.topCenter,
            heightFactor: hidden ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: AppBottomNav(current: current, onTap: onTap),
          ),
        ),
      ),
    );
  }
}
