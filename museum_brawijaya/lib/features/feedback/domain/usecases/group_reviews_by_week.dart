import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Sekelompok ulasan dalam satu bagian daftar: hari ini (0), 1 minggu lalu (1), dst.
class ReviewSection {
  const ReviewSection({required this.weeksAgo, required this.entries});
  final int weeksAgo;
  final List<FeedbackEntry> entries;
}

/// Mengelompokkan ulasan (urutan terbaru dulu): hari ini -> 0; 1-7 hari lalu -> 1; 8-14 hari lalu -> 2; dst.
List<ReviewSection> groupReviewsByWeek(List<FeedbackEntry> entries, DateTime now) {
  final groups = <int, List<FeedbackEntry>>{};
  for (final e in entries) {
    final d = e.daysAgo(now);
    final weeks = d == 0 ? 0 : ((d - 1) ~/ 7) + 1;
    (groups[weeks] ??= []).add(e);
  }
  final keys = groups.keys.toList()..sort();
  return [for (final k in keys) ReviewSection(weeksAgo: k, entries: groups[k]!)];
}
