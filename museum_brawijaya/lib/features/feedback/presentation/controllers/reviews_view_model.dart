import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/filter_reviews.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/group_reviews_by_day.dart';

/// Lama kerangka berkilau tampil setiap kali daftar dimuat (dibuka, ditarik, atau filter dipasang / dihapus).
/// Dipisah sebagai provider supaya tes bisa mengubahnya menjadi nol.
final reviewsLoadingTimeProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1500));

class ReviewsState {
  const ReviewsState({
    this.isBusy = true,
    this.failed = false,
    this.entries = const [],
    this.status,
    this.date,
    required this.now,
  });

  /// true = sedang memuat: tampil kerangka berkilau, bukan kartu.
  final bool isBusy;

  /// Pengambilan terakhir gagal (sinyal hilang); daftar lama dipertahankan.
  final bool failed;

  /// SEMUA ulasan akun ini (terbaru dulu), belum difilter.
  final List<FeedbackEntry> entries;

  final ReviewStatus? status;
  final DateRangeFilter? date;
  final DateTime now;

  bool get hasFilter => status != null || date != null;

  /// Ulasan yang cocok dengan filter yang terpasang.
  List<FeedbackEntry> get filtered => filterReviews(entries, status: status, date: date);

  /// Hasil filter dikelompokkan per hari.
  List<ReviewDay> get days => groupReviewsByDay(filtered);

  ReviewsState copyWith({
    bool? isBusy,
    bool? failed,
    List<FeedbackEntry>? entries,
    ReviewStatus? status,
    DateRangeFilter? date,
    bool clearStatus = false,
    bool clearDate = false,
    DateTime? now,
  }) =>
      ReviewsState(
        isBusy: isBusy ?? this.isBusy,
        failed: failed ?? this.failed,
        entries: entries ?? this.entries,
        status: clearStatus ? null : (status ?? this.status),
        date: clearDate ? null : (date ?? this.date),
        now: now ?? this.now,
      );
}

/// Riwayat Ulasan: seluruh ulasan yang pernah dikirim akun ini beserta status balasan admin.
/// Dibuka tanpa filter. Setiap pemuatan (dibuka / tarik ke bawah / pasang atau hapus filter) mengambil data
/// terbaru dari server dan menahan kerangka berkilau selama [reviewsLoadingTimeProvider].
/// Keluar dari halaman membuang state ini, jadi filter selalu kembali kosong saat dibuka lagi.
class ReviewsViewModel extends Notifier<ReviewsState> {
  bool _disposed = false;

  @override
  ReviewsState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_reload());
    return ReviewsState(now: ref.read(clockProvider)());
  }

  Future<List<FeedbackEntry>?> _fetch() async {
    try {
      return await ref.read(feedbackRepositoryProvider).getMyFeedback(ref.read(currentUserIdProvider));
    } on Exception {
      return null;
    }
  }

  /// Ambil data terbaru + tahan kerangka berkilau minimal sekian detik, lalu tampilkan kartu.
  Future<void> _reload() async {
    final result = _fetch();
    await Future.wait<Object?>([result, Future<void>.delayed(ref.read(reviewsLoadingTimeProvider))]);
    final list = await result;
    if (_disposed) return;
    state = state.copyWith(isBusy: false, failed: list == null, entries: list ?? state.entries, now: ref.read(clockProvider)());
  }

  /// Tarik ke bawah.
  Future<void> refresh() async {
    state = state.copyWith(isBusy: true);
    await _reload();
  }

  /// Memasang filter status (null = tanpa filter status).
  Future<void> applyStatus(ReviewStatus? status) async {
    state = state.copyWith(isBusy: true, status: status, clearStatus: status == null);
    await _reload();
  }

  /// Memasang filter tanggal (null = tanpa filter tanggal).
  Future<void> applyDate(DateRangeFilter? date) async {
    state = state.copyWith(isBusy: true, date: date, clearDate: date == null);
    await _reload();
  }

  /// Tombol silang: semua filter dihapus.
  Future<void> clearFilters() async {
    state = state.copyWith(isBusy: true, clearStatus: true, clearDate: true);
    await _reload();
  }
}

final reviewsViewModelProvider = NotifierProvider.autoDispose<ReviewsViewModel, ReviewsState>(ReviewsViewModel.new);
