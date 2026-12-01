import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';

/// Sumber data chatbot: [DummyChatbotDataSource] (tanpa server) atau [RemoteChatbotDataSource] (backend).
abstract class ChatbotDataSource {
  Future<ChatAnswer> ask(String question);
  Future<List<String>> getSuggestions();
  Future<void> sendFeedback({required ChatRating rating, required String question, required String answer, int? faqId});
}
