import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Bentuk ulasan dari server (`/api/mobile/feedback`) -> entity.
FeedbackEntry feedbackEntryFromJson(Map<String, dynamic> json) => FeedbackEntry(
      id: json['id'].toString(),
      rating: (json['rating'] as num?)?.toInt(),
      review: (json['review'] as String?) ?? '',
      photos: ((json['photos'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toList(growable: false),
      reply: json['reply'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      repliedAt: json['replied_at'] == null ? null : DateTime.parse(json['replied_at'] as String).toLocal(),
    );
