import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Status balasan yang bisa dipilih di filter.
enum ReviewStatus { replied, pending }

/// ATURAN BISNIS filter Riwayat Ulasan: status balasan dan rentang tanggal digabung (keduanya harus cocok).
/// Filter yang null = tidak dipakai.
List<FeedbackEntry> filterReviews(List<FeedbackEntry> entries, {ReviewStatus? status, DateRangeFilter? date}) {
  return entries.where((e) {
    if (status != null && e.isReplied != (status == ReviewStatus.replied)) return false;
    if (date != null && !date.contains(e.createdAt)) return false;
    return true;
  }).toList(growable: false);
}
