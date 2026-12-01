import 'package:museum_brawijaya/core/utils/date_utils.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Dummy: mengingat ulasan di memori (hilang saat aplikasi ditutup).
class DummyFeedbackDataSource implements FeedbackDataSource {
  final Map<String, List<FeedbackEntry>> _entries = {};

  @override
  Future<bool> hasSubmittedToday(String userId) async =>
      (_entries[userId] ?? const <FeedbackEntry>[]).any((e) => isSameDay(e.createdAt, DateTime.now()));

  @override
  Future<void> submit({required String userId, required String review, List<String> photoPaths = const []}) async {
    final now = DateTime.now();
    (_entries[userId] ??= []).insert(
      0,
      FeedbackEntry(id: '${now.microsecondsSinceEpoch}', review: review, photos: photoPaths, reply: null, createdAt: now),
    );
  }

  @override
  Future<void> update({
    required String userId,
    required String feedbackId,
    required String review,
    required List<String> keepPhotos,
    List<String> newPhotoPaths = const [],
  }) async {
    final list = _entries[userId] ?? [];
    final i = list.indexWhere((e) => e.id == feedbackId);
    if (i < 0 || list[i].isReplied) return;
    list[i] = list[i].copyWith(review: review, photos: [...keepPhotos, ...newPhotoPaths]);
  }

  @override
  Future<List<FeedbackEntry>> getMyFeedback(String userId) async => List.of(_entries[userId] ?? const <FeedbackEntry>[]);

  /// Khusus tes / pengembangan: meniru admin membalas ulasan terbaru [userId].
  void replyLatest(String userId, String text) {
    final list = _entries[userId];
    if (list == null || list.isEmpty) return;
    list[0] = list[0].copyWith(reply: text, repliedAt: DateTime.now());
  }
}
