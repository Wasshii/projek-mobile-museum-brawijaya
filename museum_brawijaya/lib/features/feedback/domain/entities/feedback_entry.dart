/// Satu ulasan (feedback) yang pernah dikirim akun ini.
class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    this.rating,
    required this.review,
    required this.photos,
    required this.reply,
    required this.createdAt,
    this.repliedAt,
  });

  final String id;

  /// Bintang 1-5 pada ulasan lama; null pada ulasan dari form baru (tanpa bintang).
  final int? rating;
  final String review;
  final List<String> photos; // 0-3 foto: path di server ("/uploads/...") atau file lokal (mode dummy)
  final String? reply; // balasan admin; null = belum dibalas
  final DateTime createdAt;

  /// Kapan admin membalas; null bila belum dibalas atau tanggalnya tidak tercatat.
  final DateTime? repliedAt;

  bool get isReplied => reply != null && reply!.trim().isNotEmpty;

  /// Berapa HARI KALENDER yang lalu ulasan ini dikirim (0 = hari ini).
  int daysAgo(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final day = DateTime.utc(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(day).inDays;
    return diff < 0 ? 0 : diff;
  }

  FeedbackEntry copyWith({String? review, List<String>? photos, String? reply, DateTime? repliedAt}) => FeedbackEntry(
        id: id,
        rating: rating,
        review: review ?? this.review,
        photos: photos ?? this.photos,
        reply: reply ?? this.reply,
        createdAt: createdAt,
        repliedAt: repliedAt ?? this.repliedAt,
      );
}
