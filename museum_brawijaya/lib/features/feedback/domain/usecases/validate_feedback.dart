/// Hasil pemeriksaan isian form feedback.
class FeedbackValidation {
  const FeedbackValidation({required this.emptyReview});
  final bool emptyReview;
  bool get isValid => !emptyReview;
}

/// ATURAN BISNIS feedback: teks ulasan wajib diisi (maksimal 200 karakter dibatasi kolom isian);
/// foto boleh kosong (maksimal 3).
class ValidateFeedback {
  const ValidateFeedback();
  FeedbackValidation call({required String review}) => FeedbackValidation(emptyReview: review.trim().isEmpty);
}
