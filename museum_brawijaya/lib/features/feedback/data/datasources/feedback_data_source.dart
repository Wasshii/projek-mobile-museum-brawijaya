import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// Sumber data feedback: [DummyFeedbackDataSource] (tanpa server) atau [RemoteFeedbackDataSource] (backend).
abstract class FeedbackDataSource {
  Future<bool> hasSubmittedToday(String userId);
  Future<void> submit({required String userId, required String review, List<String> photoPaths = const []});
  Future<void> update({
    required String userId,
    required String feedbackId,
    required String review,
    required List<String> keepPhotos,
    List<String> newPhotoPaths = const [],
  });
  Future<List<FeedbackEntry>> getMyFeedback(String userId);
}
