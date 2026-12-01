import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';

/// KONTRAK chatbot AI (LLM + RAG berjalan di backend; aplikasi tidak memegang API Key).
abstract class ChatbotRepository {
  /// Menjawab [question]. Melempar exception bila gagal (jaringan / server).
  Future<ChatAnswer> ask(String question);

  /// Beberapa pertanyaan saran untuk halaman awal.
  Future<List<String>> getSuggestions();

  /// Mengirim penilaian like / dislike atas satu jawaban.
  Future<void> sendFeedback({required ChatRating rating, required String question, required String answer, int? faqId});
}
