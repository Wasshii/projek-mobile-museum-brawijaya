import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';

/// "Until tomorrow!": ulasan hari ini sudah dibalas admin (atau kuota harian habis).
class FeedbackClosedView extends StatelessWidget {
  const FeedbackClosedView({super.key, required this.lc, required this.onBack});
  final AppLocalizer lc;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final body = AppTextStyles.dash(size: 14, weight: FontWeight.w400, color: kFbGrey, height: 1.4);
    return Padding(
      padding: const EdgeInsets.fromLTRB(41, 0, 41, 26),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(lc.t('fb_done_title'), textAlign: TextAlign.center, style: AppTextStyles.dash(size: 26, weight: FontWeight.w800, color: kFbGreen, height: 1.2)),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 280,
                    child: Text.rich(
                      TextSpan(style: body, children: [
                        TextSpan(text: lc.t('fb_done_pre')),
                        TextSpan(text: lc.t('fb_done_bold'), style: body.copyWith(fontWeight: FontWeight.w800, color: kFbGreen)),
                        TextSpan(text: lc.t('fb_done_post')),
                      ]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          FeedbackPillButton(label: lc.t('rv_back'), onTap: onBack),
        ],
      ),
    );
  }
}
