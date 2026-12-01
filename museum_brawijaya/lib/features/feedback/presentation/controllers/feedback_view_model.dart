import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/validate_feedback.dart';

/// Tahap halaman Feedback.
///  - [form]      : mengisi (atau mengubah) ulasan
///  - [submitted] : ulasan hari ini terkirim dan belum dibalas (bisa Edit)
///  - [closed]    : "Until tomorrow!" (hari ini sudah dibalas admin / kuota harian habis)
enum FeedbackStage { loading, form, submitted, closed }

/// Foto dari server berupa path "/uploads/..."; selain itu file di HP.
bool isRemotePhoto(String path) => path.startsWith('/uploads/');

class FeedbackState {
  const FeedbackState({
    this.stage = FeedbackStage.loading,
    this.today,
    this.editing = false,
    this.photos = const [],
    this.initialReview = '',
    this.formRevision = 0,
    this.errorKey,
    this.errorText,
  });

  final FeedbackStage stage;

  /// Ulasan yang dikirim akun ini HARI INI (null bila belum).
  final FeedbackEntry? today;

  /// true = form dipakai untuk mengubah [today], bukan mengirim baru.
  final bool editing;

  /// Foto di form: path server (foto lama) dan/atau file di HP (foto baru). Maksimal [FeedbackViewModel.maxPhotos].
  final List<String> photos;

  /// Isi awal kolom ulasan saat form dibuka (terisi saat Edit).
  final String initialReview;

  /// Naik setiap form dibuka, supaya kolom ulasan dibuat ulang dengan isi awal yang benar.
  final int formRevision;

  final String? errorKey;
  final String? errorText;

  bool get canAddPhoto => photos.length < FeedbackViewModel.maxPhotos;

  FeedbackState copyWith({
    FeedbackStage? stage,
    FeedbackEntry? today,
    bool? editing,
    List<String>? photos,
    String? initialReview,
    int? formRevision,
    String? errorKey,
    String? errorText,
    bool clearError = false,
  }) =>
      FeedbackState(
        stage: stage ?? this.stage,
        today: today ?? this.today,
        editing: editing ?? this.editing,
        photos: photos ?? this.photos,
        initialReview: initialReview ?? this.initialReview,
        formRevision: formRevision ?? this.formRevision,
        errorKey: clearError ? null : (errorKey ?? this.errorKey),
        errorText: clearError ? null : (errorText ?? this.errorText),
      );
}

/// Feedback: ulasan teks (wajib, maks 200 karakter) + foto (opsional, maks 3). Hanya 1x per hari per akun.
/// Ulasan bisa diubah (Edit) selama belum dibalas admin. Saat halaman "terkirim" terbuka, balasan admin
/// dipantau berkala; begitu ada balasan, tampilan berpindah ke "Until tomorrow!".
class FeedbackViewModel extends Notifier<FeedbackState> {
  static const int maxReviewLength = 200;
  static const int maxPhotos = 3;
  static const Duration pollEvery = Duration(seconds: 6);

  final ValidateFeedback _validate = const ValidateFeedback();
  Timer? _poll;

  @override
  FeedbackState build() {
    var disposed = false;
    ref.onDispose(() {
      disposed = true;
      _poll?.cancel();
    });
    unawaited(_load(() => disposed));
    return const FeedbackState();
  }

  /// Ulasan terbaru yang dikirim HARI INI, atau null.
  Future<FeedbackEntry?> _fetchToday() async {
    final entries = await ref.read(feedbackRepositoryProvider).getMyFeedback(ref.read(currentUserIdProvider));
    final now = DateTime.now();
    for (final e in entries) {
      if (e.daysAgo(now) == 0) return e;
    }
    return null;
  }

  Future<void> _load(bool Function() isDisposed) async {
    FeedbackEntry? today;
    try {
      today = await _fetchToday();
    } on Exception {
      today = null; // gagal sesaat: anggap belum mengirim (server tetap menolak kiriman kedua)
    }
    if (isDisposed()) return;
    _show(today);
  }

  /// Menentukan tampilan dari ulasan hari ini.
  void _show(FeedbackEntry? today) {
    if (today == null) {
      _poll?.cancel();
      state = state.copyWith(stage: FeedbackStage.form, editing: false, initialReview: '', formRevision: state.formRevision + 1, photos: const []);
    } else if (today.isReplied) {
      _poll?.cancel();
      state = state.copyWith(stage: FeedbackStage.closed, today: today);
    } else {
      state = state.copyWith(stage: FeedbackStage.submitted, today: today, editing: false, photos: const []);
      _startPolling();
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(pollEvery, (_) => unawaited(checkReply()));
  }

  /// Memeriksa apakah admin sudah membalas ulasan hari ini (dipanggil berkala; boleh dipanggil langsung).
  Future<void> checkReply() async {
    if (state.stage != FeedbackStage.submitted) return;
    try {
      final today = await _fetchToday();
      if (state.stage != FeedbackStage.submitted) return;
      if (today != null && today.isReplied) {
        _poll?.cancel();
        state = state.copyWith(stage: FeedbackStage.closed, today: today);
      }
    } on Exception {
      // gagal sesaat: dicoba lagi pada putaran berikutnya
    }
  }

  /// Menambah foto (yang melebihi batas 3 diabaikan, foto yang sama tidak ditambah dua kali).
  void addPhotos(List<String> paths) {
    final merged = [...state.photos];
    for (final p in paths) {
      if (merged.length >= maxPhotos) break;
      if (!merged.contains(p)) merged.add(p);
    }
    state = state.copyWith(photos: merged);
  }

  /// Menghapus satu foto. Teks ulasan TIDAK ikut berubah.
  void removePhoto(String path) => state = state.copyWith(photos: state.photos.where((p) => p != path).toList());

  /// Tombol Edit di halaman "terkirim": form dibuka lagi berisi ulasan dan foto sebelumnya.
  void startEdit() {
    final today = state.today;
    if (today == null || today.isReplied) return;
    _poll?.cancel();
    state = state.copyWith(
      stage: FeedbackStage.form,
      editing: true,
      photos: today.photos,
      initialReview: today.review,
      formRevision: state.formRevision + 1,
      clearError: true,
    );
  }

  /// Batal mengedit: kembali ke halaman "terkirim" tanpa mengubah apa pun.
  void cancelEdit() {
    if (state.today != null) _show(state.today);
  }

  /// Aturan form ada di use case ValidateFeedback.
  FeedbackValidation validate(String review) => _validate(review: review);

  /// Mengirim ulasan baru, atau menyimpan perubahan bila sedang Edit. Mengembalikan false jika gagal
  /// ([FeedbackState.errorKey] / [FeedbackState.errorText] berisi alasannya). Bila berhasil, tampilan
  /// berpindah ke "terkirim".
  Future<bool> submit(String review) async {
    state = state.copyWith(clearError: true);
    if (!validate(review).isValid) {
      state = state.copyWith(errorKey: 'fb_review_required');
      return false;
    }
    final repository = ref.read(feedbackRepositoryProvider);
    final userId = ref.read(currentUserIdProvider);
    try {
      final editing = state.today;
      if (state.editing && editing != null) {
        await repository.update(
          userId: userId,
          feedbackId: editing.id,
          review: review.trim(),
          keepPhotos: state.photos.where(isRemotePhoto).toList(),
          newPhotoPaths: state.photos.where((p) => !isRemotePhoto(p)).toList(),
        );
      } else {
        await repository.submit(userId: userId, review: review.trim(), photoPaths: state.photos);
      }
      _show(await _fetchToday());
      return true;
    } on ApiException catch (e) {
      if (e.code == 'already_sent_today' || e.code == 'already_replied') {
        // Kuota habis / sudah dibalas: tampilkan kondisi terbaru dari server
        try {
          _show(await _fetchToday());
        } on Exception {
          state = state.copyWith(stage: FeedbackStage.closed);
        }
        return false;
      }
      // 4xx = server menolak isian (foto terlalu besar / jenis salah, dll.): tampilkan alasannya.
      final rejected = e.statusCode >= 400 && e.statusCode < 500 && e.message.isNotEmpty;
      state = state.copyWith(
        errorKey: e.statusCode == 0 ? 'login_network' : 'error_generic',
        errorText: rejected ? e.message : null,
      );
      return false;
    } on Exception {
      state = state.copyWith(errorKey: 'error_generic');
      return false;
    }
  }
}

final feedbackViewModelProvider = NotifierProvider.autoDispose<FeedbackViewModel, FeedbackState>(FeedbackViewModel.new);
