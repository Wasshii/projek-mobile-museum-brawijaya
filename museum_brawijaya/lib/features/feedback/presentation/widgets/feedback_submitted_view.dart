import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';

/// Isi ulasan: judul + tanggal, teks (bisa digulir), lalu "Foto Ulasan Anda" + foto + "Lihat Foto".
/// Dipakai di halaman "terkirim" dan di detail ulasan.
class FeedbackEntryCard extends StatelessWidget {
  const FeedbackEntryCard({super.key, required this.lc, required this.entry, required this.onOpenPhotos, this.textHeight = 150});
  final AppLocalizer lc;
  final FeedbackEntry entry;
  final VoidCallback onOpenPhotos;
  final double textHeight;

  @override
  Widget build(BuildContext context) {
    final title = AppTextStyles.dash(size: 12, weight: FontWeight.w500);
    return FeedbackCard(
      padding: const EdgeInsets.fromLTRB(40, 28, 22, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(lc.t('fb_your_review'), style: title), Text(formatSlashDate(entry.createdAt), style: title)],
            ),
          ),
          const SizedBox(height: 28),
          FeedbackScrollText(text: entry.review, height: textHeight),
          if (entry.photos.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(lc.t('fb_your_photos'), style: title),
            const SizedBox(height: 12),
            FeedbackPhotoStrip(photos: entry.photos, onTap: onOpenPhotos, counterAtEnd: false),
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpenPhotos,
              child: Text(lc.t('fb_see_photos'), style: AppTextStyles.dash(size: 12, weight: FontWeight.w500, color: kFbBlue)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Setelah ulasan terkirim dan BELUM dibalas: kartu ulasan + tombol Edit dan Back.
class FeedbackSubmittedView extends StatelessWidget {
  const FeedbackSubmittedView({super.key, required this.lc, required this.entry, required this.onEdit, required this.onBack, required this.onOpenPhotos});
  final AppLocalizer lc;
  final FeedbackEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onBack;
  final VoidCallback onOpenPhotos;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 28, 36, 0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: FeedbackEntryCard(lc: lc, entry: entry, onOpenPhotos: onOpenPhotos),
            ),
          ),
          const SizedBox(height: 16),
          FeedbackPillButton(label: lc.t('fb_edit'), color: kFbGreen, onTap: onEdit),
          const SizedBox(height: 16),
          FeedbackPillButton(label: lc.t('rv_back'), onTap: onBack),
          const SizedBox(height: 26),
        ],
      ),
    );
  }
}
