import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';

/// JSON backend -> [ChatAnswer].
/// Bentuk: { status: "answered" | "rejected", answer, suggestions: [...], faq_id }
ChatAnswer chatAnswerFromJson(Map<String, dynamic> json) {
  return ChatAnswer(
    text: (json['answer'] as String?)?.trim() ?? '',
    rejected: json['status'] == 'rejected',
    suggestions: ((json['suggestions'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(growable: false),
    faqId: (json['faq_id'] as num?)?.toInt(),
  );
}
