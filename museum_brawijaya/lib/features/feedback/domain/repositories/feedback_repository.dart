import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';

/// KONTRAK penyimpanan feedback (1x per hari per akun).
abstract class FeedbackRepository {
  Future<bool> hasSubmittedToday(String userId);

  /// [photoPaths]: file foto di HP (maksimal 3).
  Future<void> submit({required String userId, required String review, List<String> photoPaths = const []});

  /// Mengubah ulasan yang BELUM dibalas admin.
  /// [keepPhotos] = foto lama (path server) yang dipertahankan, [newPhotoPaths] = file foto baru di HP.
  Future<void> update({
    required String userId,
    required String feedbackId,
    required String review,
    required List<String> keepPhotos,
    List<String> newPhotoPaths = const [],
  });

  /// Semua ulasan milik akun ini (terbaru dulu).
  Future<List<FeedbackEntry>> getMyFeedback(String userId);
}
