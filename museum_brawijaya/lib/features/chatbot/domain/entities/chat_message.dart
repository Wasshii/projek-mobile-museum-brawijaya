enum ChatRole { user, assistant }

/// normal = jawaban biasa, rejected = di luar cakupan (disertai saran pertanyaan), error = gagal menjawab.
enum ChatMessageKind { normal, rejected, error }

enum ChatRating { none, like, dislike }

/// Satu gelembung percakapan.
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.kind = ChatMessageKind.normal,
    this.suggestions = const [],
    this.rating = ChatRating.none,
    this.question,
    this.faqId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final ChatRole role;
  final String text;
  final ChatMessageKind kind;

  /// Saran pertanyaan lain (hanya untuk jawaban yang ditolak).
  final List<String> suggestions;
  final ChatRating rating;

  /// Pertanyaan pengguna yang dijawab pesan ini (dipakai untuk feedback).
  final String? question;
  final int? faqId;
  final DateTime createdAt;

  /// Baru saja dibuat (dipakai untuk memutar animasi masuk hanya sekali).
  bool get isFresh => DateTime.now().difference(createdAt).inMilliseconds < 800;

  ChatMessage copyWith({ChatRating? rating}) => ChatMessage(
        id: id,
        role: role,
        text: text,
        kind: kind,
        suggestions: suggestions,
        rating: rating ?? this.rating,
        question: question,
        faqId: faqId,
        createdAt: createdAt,
      );
}
