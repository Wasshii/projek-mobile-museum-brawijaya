import 'package:flutter/material.dart';

/// Baris atas: tombol kembali (kiri) + garis indikator halaman (tengah).
/// Dipakai di onboarding (3 garis) dan form Sign Up (4 garis).
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.count, required this.active, required this.onBack, this.showBack = true});
  final int count;
  final int active;
  final VoidCallback onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AnimatedOpacity(
              opacity: showBack ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !showBack,
                child: IconButton(
                  onPressed: onBack,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                ),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              count,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: i == active ? Colors.black : const Color(0xFFC8C8C8),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
