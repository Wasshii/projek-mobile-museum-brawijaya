import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';

/// Pilihan 2 segmen (Email | Phone). Blok hitam bergeser halus.
class AuthToggle extends StatelessWidget {
  const AuthToggle({super.key, required this.isRight, required this.leftLabel, required this.rightLabel, required this.onChanged});
  final bool isRight;
  final String leftLabel;
  final String rightLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const dur = Duration(milliseconds: 250);

    Widget label(String text, bool selected, bool right) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(right),
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: dur,
                style: AppTextStyles.body(size: 15, color: selected ? Colors.white : Colors.black, weight: FontWeight.w500),
                child: Text(text),
              ),
            ),
          ),
        );

    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(31),
        border: Border.all(color: Colors.black, width: 2.5),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: dur,
            curve: Curves.easeOut,
            alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(31))),
            ),
          ),
          Row(children: [label(leftLabel, !isRight, false), label(rightLabel, isRight, true)]),
        ],
      ),
    );
  }
}
