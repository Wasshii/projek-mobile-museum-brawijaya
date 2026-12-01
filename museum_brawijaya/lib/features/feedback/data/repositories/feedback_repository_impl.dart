import 'package:museum_brawijaya/features/feedback/data/datasources/feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/domain/repositories/feedback_repository.dart';

/// Implementasi [FeedbackRepository].
class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._dataSource);
  final FeedbackDataSource _dataSource;

  @override
  Future<bool> hasSubmittedToday(String userId) => _dataSource.hasSubmittedToday(userId);

  @override
  Future<void> submit({required String userId, required String review, List<String> photoPaths = const []}) =>
      _dataSource.submit(userId: userId, review: review, photoPaths: photoPaths);

  @override
  Future<void> update({
    required String userId,
    required String feedbackId,
    required String review,
    required List<String> keepPhotos,
    List<String> newPhotoPaths = const [],
  }) =>
      _dataSource.update(userId: userId, feedbackId: feedbackId, review: review, keepPhotos: keepPhotos, newPhotoPaths: newPhotoPaths);

  @override
  Future<List<FeedbackEntry>> getMyFeedback(String userId) => _dataSource.getMyFeedback(userId);
}
