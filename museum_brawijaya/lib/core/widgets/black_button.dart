import 'package:flutter/material.dart';

/// Tombol hitam bulat penuh seperti di desain, dengan efek tekan halus.
class BlackButton extends StatefulWidget {
  const BlackButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.textStyle,
    this.color = Colors.black,
    this.loading = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final TextStyle? textStyle;
  final Color color; // hitam (default) atau merah untuk Cancel

  /// true = label diganti animasi memuat dan tombol tidak bisa diketuk.
  final bool loading;

  @override
  State<BlackButton> createState() => _BlackButtonState();
}

class _BlackButtonState extends State<BlackButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.loading ? null : widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: widget.color, borderRadius: BorderRadius.circular(28)),
          child: widget.loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: widget.textStyle?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15) ??
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
