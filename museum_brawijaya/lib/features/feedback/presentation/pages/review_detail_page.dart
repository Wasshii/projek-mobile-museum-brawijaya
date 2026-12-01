import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_submitted_view.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/photo_viewer.dart';

/// Detail satu ulasan dari menu Ulasan: ulasan beserta foto, dan balasan admin (bila sudah ada).
/// Halaman bisa ditarik naik / turun (tanpa penunjuk gulir); ada pudar di atas tombol Back.
/// Back -> kembali ke daftar Ulasan.
class ReviewDetailPage extends ConsumerWidget {
  const ReviewDetailPage({super.key, required this.entry});
  final FeedbackEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final title = AppTextStyles.dash(size: 12, weight: FontWeight.w500);

    return Scaffold(
      backgroundColor: kFbBg,
      body: SafeArea(
        child: Column(
          children: [
            FeedbackHeader(title: lc.t('fb_title'), onBack: () => context.pop()),
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(36, 28, 36, 48),
                    child: Column(
                      children: [
                        FeedbackEntryCard(
                          lc: lc,
                          entry: entry,
                          onOpenPhotos: () => unawaited(showFeedbackPhotoViewer(context, photos: entry.photos)),
                        ),
                        if (entry.isReplied) ...[
                          const SizedBox(height: 22),
                          FeedbackCard(
                            radius: 50,
                            padding: const EdgeInsets.fromLTRB(40, 28, 22, 30),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 18),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(lc.t('fb_replied_by'), style: title),
                                      if (entry.repliedAt != null) Text(formatSlashDate(entry.repliedAt!), style: title),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 28),
                                FeedbackScrollText(text: entry.reply!, height: 130),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // pudar ("awan") di atas tombol Back
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 44,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [kFbBg, kFbBg.withValues(alpha: 0)])),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(41, 8, 41, 26),
              child: FeedbackPillButton(label: lc.t('rv_back'), onTap: () => context.pop()),
            ),
          ],
        ),
      ),
    );
  }
}
