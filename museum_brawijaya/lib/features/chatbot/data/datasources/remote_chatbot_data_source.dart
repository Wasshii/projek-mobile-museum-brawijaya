import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/core/network/api_config.dart';
import 'package:museum_brawijaya/features/chatbot/data/datasources/chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/data/models/chat_answer_dto.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';

/// Chatbot lewat backend (`/api/mobile/chatbot`). LLM Gemini + RAG berjalan di server;
/// API Key Gemini tidak pernah ada di aplikasi ini. Akun diambil server dari token.
class RemoteChatbotDataSource implements ChatbotDataSource {
  RemoteChatbotDataSource(this._api);
  final ApiClient _api;

  @override
  Future<ChatAnswer> ask(String question) async {
    // Jawaban AI bisa lebih lama dari permintaan biasa -> batas waktu lebih panjang.
    final res = await _api.post('/api/mobile/chatbot/ask', body: {'question': question}, timeout: ApiConfig.chatTimeout);
    return chatAnswerFromJson(res);
  }

  @override
  Future<List<String>> getSuggestions() async {
    final res = await _api.get('/api/mobile/chatbot/suggestions');
    return ((res['suggestions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<void> sendFeedback({required ChatRating rating, required String question, required String answer, int? faqId}) async {
    await _api.post('/api/mobile/chatbot/feedback', body: {
      'rating': rating == ChatRating.like ? 'like' : 'dislike',
      'question': question,
      'answer': answer,
      if (faqId != null) 'faq_id': faqId,
    });
  }
}
