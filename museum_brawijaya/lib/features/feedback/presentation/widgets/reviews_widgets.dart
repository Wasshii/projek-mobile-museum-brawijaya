import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/widgets/state_message.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';

const Color kReviewGreen = Color(0xFF2BE000); // "Telah Di balas"
const Color kReviewRed = Color(0xFFFF2D00); // "Belum Di balas"

/// Kartu satu ulasan: ikon chat, cuplikan ulasan, status balasan, dan panah ke detail.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.entry, required this.lc, required this.onOpen});
  final FeedbackEntry entry;
  final AppLocalizer lc;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final replied = entry.isReplied;
    final text = entry.review.trim().isEmpty ? (entry.rating != null ? '${entry.rating} / 5' : '-') : entry.review.trim();
    final small = AppTextStyles.dash(size: 9, weight: FontWeight.w500);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.fromLTRB(36, 0, 36, 36),
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Colors.black),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 10, weight: FontWeight.w500, color: kFbGrey, height: 1.35)),
                  const SizedBox(height: 5),
                  Text.rich(TextSpan(style: small, children: [
                    TextSpan(text: '${lc.t('rv_card_status')} '),
                    TextSpan(
                      text: lc.t(replied ? 'rv_card_replied' : 'rv_card_pending'),
                      style: small.copyWith(color: replied ? kReviewGreen : kReviewRed),
                    ),
                  ])),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan kosong. [noEntries] true = akun ini belum punya ulasan (ada tombol Order);
/// false = ada ulasan tetapi tidak ada yang cocok dengan filter. [failed] = gagal terhubung ke server.
class ReviewsEmptyView extends StatelessWidget {
  const ReviewsEmptyView({super.key, required this.lc, required this.noEntries, required this.failed, required this.onOrder});
  final AppLocalizer lc;
  final bool noEntries;
  final bool failed;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    if (failed) return StateMessage(title: rv2(lc, 'rv2_conn_title'), subtitle: rv2(lc, 'rv2_conn_sub'));
    if (noEntries) {
      return StateMessage(
        title: rv2(lc, 'rv2_rv_title'),
        subtitle: rv2(lc, 'rv2_rv_sub'),
        buttonLabel: lc.t('rv_order'),
        onButton: onOrder, // ke halaman pemilihan jenis tiket
      );
    }
    return StateMessage(title: lc.t('rv_no_match'));
  }
}
