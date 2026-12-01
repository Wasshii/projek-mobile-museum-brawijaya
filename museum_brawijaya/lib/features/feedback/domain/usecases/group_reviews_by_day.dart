import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Ulasan yang dikirim pada satu hari kalender.
class ReviewDay {
  const ReviewDay({required this.day, required this.entries});
  final DateTime day; // hanya tanggalnya
  final List<FeedbackEntry> entries;
}

/// Mengelompokkan ulasan per hari kalender, terbaru di atas (hari dan ulasan di dalamnya).
List<ReviewDay> groupReviewsByDay(List<FeedbackEntry> entries) {
  final sorted = [...entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final days = <ReviewDay>[];
  for (final e in sorted) {
    final day = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
    if (days.isNotEmpty && days.last.day == day) {
      days.last.entries.add(e);
    } else {
      days.add(ReviewDay(day: day, entries: [e]));
    }
  }
  return days;
}
