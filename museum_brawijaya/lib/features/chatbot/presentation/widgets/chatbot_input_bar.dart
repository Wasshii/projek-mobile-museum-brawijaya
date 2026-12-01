import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Form input Chat AI: kotak gelap membulat + tombol panah putih bulat di kanan.
/// Saat AI memproses ([generating]) pertanyaan tetap tampil dan tombol berubah menjadi stop.
/// Hanya tampilan; controller / focus dimiliki halaman, aksi lewat callback.
class ChatbotInputBar extends StatelessWidget {
  const ChatbotInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.canSend,
    required this.generating,
    required this.onChanged,
    required this.onSend,
    required this.onStop,
  });

  static const double height = 63;

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool canSend;
  final bool generating;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(20, 0, 13, 0),
      decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(32)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: generating,
              onChanged: onChanged,
              onSubmitted: (_) {
                if (canSend && !generating) onSend();
              },
              inputFormatters: [LengthLimitingTextInputFormatter(200)], // sama dengan batas backend
              textInputAction: TextInputAction.send,
              maxLines: 1,
              cursorColor: Colors.white,
              style: AppTextStyles.dash(size: 14, weight: FontWeight.w500, color: Colors.white),
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle: AppTextStyles.dash(size: 15, weight: FontWeight.w500, color: const Color(0x99FFFFFF)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: generating
                ? _StopButton(key: const ValueKey('stop'), onTap: onStop)
                : _SendButton(key: const ValueKey('send'), enabled: canSend, onTap: onSend),
          ),
        ],
      ),
    );
  }
}

/// Lingkaran putih dengan panah ke atas.
class _SendButton extends StatelessWidget {
  const _SendButton({super.key, required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.7,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.arrow_upward_rounded, size: 24, color: Colors.black),
        ),
      ),
    );
  }
}

/// Tombol stop: cincin putih yang berputar + kotak di tengah (selama AI memproses).
class _StopButton extends StatefulWidget {
  const _StopButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  State<_StopButton> createState() => _StopButtonState();
}

class _StopButtonState extends State<_StopButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Stack(
          alignment: Alignment.center,
          children: [
            RotationTransition(turns: _c, child: const CustomPaint(size: Size(34, 34), painter: _RingPainter())),
            Container(width: 12, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3))),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    canvas.drawArc(rect, 0.35, math.pi * 1.55, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}
