/// Jawaban dari asisten AI.
class ChatAnswer {
  const ChatAnswer({required this.text, required this.rejected, this.suggestions = const [], this.faqId});

  final String text;

  /// true = pertanyaan di luar cakupan / tidak tersedia (alur "tertolak").
  final bool rejected;
  final List<String> suggestions;
  final int? faqId;
}
