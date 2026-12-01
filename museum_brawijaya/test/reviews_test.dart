// Riwayat Ulasan: filter status + tanggal, pengelompokan per hari, dan ViewModel.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/dummy_feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/filter_reviews.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/group_reviews_by_day.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/reviews_view_model.dart';

FeedbackEntry _e(String id, DateTime at, {String? reply}) =>
    FeedbackEntry(id: id, review: 'ulasan $id', photos: const [], reply: reply, createdAt: at);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  final now = DateTime(2026, 11, 11, 10);
  final entries = [
    _e('a', DateTime(2026, 11, 11, 9), reply: 'ok'), // hari ini, dibalas
    _e('b', DateTime(2026, 11, 11, 8)), // hari ini, belum
    _e('c', DateTime(2026, 11, 9, 20)), // 2 hari lalu, belum
    _e('d', DateTime(2026, 10, 20, 12), reply: 'ok'), // 22 hari lalu, dibalas
  ];

  group('filterReviews', () {
    test('tanpa filter -> semua', () => expect(filterReviews(entries).length, 4));

    test('status', () {
      expect(filterReviews(entries, status: ReviewStatus.replied).map((e) => e.id), ['a', 'd']);
      expect(filterReviews(entries, status: ReviewStatus.pending).map((e) => e.id), ['b', 'c']);
    });

    test('tanggal: 7 / 14 / 30 hari terakhir, kedua ujung ikut dihitung', () {
      expect(filterReviews(entries, date: DateRangeFilter.lastDays(7, now)).map((e) => e.id), ['a', 'b', 'c']);
      expect(filterReviews(entries, date: DateRangeFilter.lastDays(30, now)).length, 4);
      final manual = DateRangeFilter(from: DateTime(2026, 11, 9), to: DateTime(2026, 11, 9));
      expect(filterReviews(entries, date: manual).map((e) => e.id), ['c']);
    });

    test('status + tanggal digabung (keduanya harus cocok)', () {
      final r = filterReviews(entries, status: ReviewStatus.pending, date: DateRangeFilter.lastDays(7, now));
      expect(r.map((e) => e.id), ['b', 'c']);
    });
  });

  test('groupReviewsByDay: per hari kalender, terbaru di atas', () {
    final days = groupReviewsByDay(entries.reversed.toList()); // urutan masukan dibalik
    expect(days.length, 3);
    expect(days.first.day, DateTime(2026, 11, 11));
    expect(days.first.entries.map((e) => e.id), ['a', 'b']);
    expect(days.last.day, DateTime(2026, 10, 20));
  });

  test('ViewModel: dibuka tanpa filter, pasang / hapus filter', () async {
    final ds = DummyFeedbackDataSource();
    await ds.submit(userId: 'u1', review: 'pertama');
    await ds.submit(userId: 'u1', review: 'kedua');
    ds.replyLatest('u1', 'terima kasih'); // "kedua" dibalas, "pertama" belum

    final c = ProviderContainer(overrides: [
      sessionStoreProvider.overrideWithValue(MemorySessionStore()),
      feedbackDataSourceProvider.overrideWithValue(ds),
      reviewsLoadingTimeProvider.overrideWithValue(Duration.zero),
    ]);
    addTearDown(c.dispose);
    c.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u1', name: 'Budi', email: 'budi@gmail.com'));
    c.listen(reviewsViewModelProvider, (_, __) {});
    ReviewsState s() => c.read(reviewsViewModelProvider);
    final vm = c.read(reviewsViewModelProvider.notifier);

    expect(s().isBusy, isTrue); // memuat dulu (kerangka berkilau)
    await _settle();
    expect(s().isBusy, isFalse);
    expect(s().hasFilter, isFalse); // dibuka tanpa filter
    expect(s().filtered.length, 2);

    await vm.applyStatus(ReviewStatus.replied);
    expect(s().filtered.map((e) => e.review), ['kedua']);
    expect(s().hasFilter, isTrue);

    await vm.applyDate(DateRangeFilter.lastDays(7, DateTime.now()));
    expect(s().date, isNotNull);
    expect(s().filtered.length, 1);

    await vm.clearFilters();
    expect(s().hasFilter, isFalse);
    expect(s().filtered.length, 2);

    ds.replyLatest('u1', 'lagi'); // admin membalas lagi -> terlihat setelah tarik ke bawah
    await vm.refresh();
    expect(s().isBusy, isFalse);
  });
}
