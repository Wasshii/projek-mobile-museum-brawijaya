import 'package:museum_brawijaya/features/chatbot/data/datasources/chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';
import 'package:museum_brawijaya/features/chatbot/domain/repositories/chatbot_repository.dart';

/// Implementasi [ChatbotRepository].
class ChatbotRepositoryImpl implements ChatbotRepository {
  ChatbotRepositoryImpl(this._dataSource);
  final ChatbotDataSource _dataSource;

  @override
  Future<ChatAnswer> ask(String question) => _dataSource.ask(question);

  @override
  Future<List<String>> getSuggestions() => _dataSource.getSuggestions();

  @override
  Future<void> sendFeedback({required ChatRating rating, required String question, required String answer, int? faqId}) =>
      _dataSource.sendFeedback(rating: rating, question: question, answer: answer, faqId: faqId);
}
