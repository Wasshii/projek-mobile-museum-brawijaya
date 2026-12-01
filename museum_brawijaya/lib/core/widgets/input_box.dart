import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

const Color kErrorColor = Color(0xFFFF2D2D);

/// Kolom input bergaya desain:
/// - label mengecil & naik saat diklik/diisi (kembali turun jika kosong)
/// - jika [errorText] ada: border & label merah, pesan muncul di atas kolom,
///   dan kolom bergetar kecil setiap [shakeTrigger] bertambah.
class InputBox extends StatefulWidget {
  const InputBox({
    super.key,
    required this.controller,
    this.label,
    this.errorText,
    this.shakeTrigger = 0,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.suffix,
    this.prefix,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
  });

  final TextEditingController controller;
  final String? label;
  final String? errorText;
  final int shakeTrigger;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final Widget? suffix;
  final Widget? prefix;
  final TextCapitalization textCapitalization;
  final bool autocorrect;

  @override
  State<InputBox> createState() => _InputBoxState();
}

class _InputBoxState extends State<InputBox> with SingleTickerProviderStateMixin {
  late final AnimationController _shake =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(covariant InputBox old) {
    super.didUpdateWidget(old);
    if (old.shakeTrigger != widget.shakeTrigger) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final err = widget.errorText;
    final has = err != null;
    final hasLabel = widget.label != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero).animate(anim),
                child: child,
              ),
            ),
            child: has
                ? Padding(
                    key: ValueKey(err),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: kErrorColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(err, style: AppTextStyles.body(size: 14, color: kErrorColor))),
                      ],
                    ),
                  )
                : const SizedBox(key: ValueKey('none'), width: double.infinity),
          ),
        ),
        AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(
            offset: Offset(math.sin(_shake.value * math.pi * 5) * 7 * (1 - _shake.value), 0),
            child: child,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: has ? kErrorColor : Colors.black, width: 2.5),
            ),
            child: TextField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              onSubmitted: (_) => widget.onSubmitted?.call(),
              textInputAction: TextInputAction.done,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.textCapitalization,
              autocorrect: widget.autocorrect,
              enableSuggestions: widget.autocorrect,
              obscureText: widget.obscureText,
              cursorColor: Colors.black,
              style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500),
              inputFormatters: widget.inputFormatters,
              decoration: InputDecoration(
                labelText: widget.label,
                labelStyle: AppTextStyles.body(size: 15, color: Colors.black),
                floatingLabelStyle: AppTextStyles.body(size: 12, color: has ? kErrorColor : const Color(0xFF777777)),
                floatingLabelBehavior: FloatingLabelBehavior.auto,
                border: InputBorder.none,
                contentPadding: EdgeInsets.fromLTRB(
                    widget.prefix != null ? 12 : 20, hasLabel ? 14 : 20, widget.suffix != null ? 4 : 20, hasLabel ? 14 : 20),
                prefixIcon: widget.prefix == null
                    ? null
                    : Padding(padding: const EdgeInsets.only(left: 20, right: 4), child: widget.prefix),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: widget.suffix == null
                    ? null
                    : Padding(padding: const EdgeInsets.only(right: 10), child: widget.suffix),
                suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
