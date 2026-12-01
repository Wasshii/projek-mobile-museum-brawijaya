import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/filter/filter_sheets.dart';
import 'package:museum_brawijaya/core/widgets/filter/filter_widgets.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/filter_reviews.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/reviews_view_model.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/reviews_widgets.dart';

/// Menu samping "Ulasan" -> Riwayat Ulasan: semua ulasan yang pernah dikirim akun ini, dikelompokkan per hari,
/// dengan status balasan admin. Dibuka tanpa filter dan selalu memuat dulu (kerangka berkilau 1,5 detik).
/// Tarik ke bawah (di bawah tombol filter) untuk memuat ulang. Komponen filter / kerangka / tarik-muat-ulang
/// dipakai bersama dengan Histori Tiket (core/widgets/filter).
class ReviewsPage extends ConsumerWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final state = ref.watch(reviewsViewModelProvider);
    final vm = ref.read(reviewsViewModelProvider.notifier);

    Future<void> chooseStatus() async {
      final choice = await showOptionFilterSheet<ReviewStatus>(
        context,
        title: lc.t('rv_filter_status'),
        options: [
          FilterOption(ReviewStatus.replied, lc.t('rv_f_replied')),
          FilterOption(ReviewStatus.pending, lc.t('rv_f_pending')),
        ],
        current: state.status,
      );
      if (choice != null) unawaited(vm.applyStatus(choice.value));
    }

    Future<void> chooseDate() async {
      final choice = await showDateFilterSheet(context, state.date, state.now);
      if (choice != null) unawaited(vm.applyDate(choice.value));
    }

    final children = <Widget>[];
    for (final day in state.days) {
      children.add(DayHeader(day: day.day, now: state.now, lc: lc));
      for (final e in day.entries) {
        children.add(ReviewCard(entry: e, lc: lc, onOpen: () => context.push(AppRoutes.reviewDetail, extra: e)));
      }
    }

    return Scaffold(
      backgroundColor: kFbBg,
      body: SafeArea(
        child: Column(
          children: [
            FeedbackHeader(title: lc.t('rv_page_title'), onBack: () => context.pop()),
            const SizedBox(height: 22),
            FilterPillBar(
              hasFilter: state.hasFilter,
              onClear: () => unawaited(vm.clearFilters()),
              pills: [
                FilterPillData(
                  label: state.status == null ? lc.t('rv_status') : lc.t(state.status == ReviewStatus.replied ? 'rv_f_replied' : 'rv_f_pending'),
                  active: state.status != null,
                  onTap: chooseStatus,
                ),
                FilterPillData(label: state.date == null ? lc.t('rv_date') : dateRangeLabel(state.date!, lc), active: state.date != null, onTap: chooseDate),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: RefreshableFadeList(
                onRefresh: vm.refresh,
                slivers: [
                  if (state.isBusy)
                    const SliverToBoxAdapter(child: GlossyPillSkeletonList())
                  else if (children.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ReviewsEmptyView(
                        lc: lc,
                        noEntries: state.entries.isEmpty,
                        failed: state.failed && state.entries.isEmpty,
                        onOrder: () => context.go(AppRoutes.orders), // langsung ke pemilihan jenis tiket
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 22, bottom: 48),
                      sliver: SliverList(delegate: SliverChildListDelegate(children)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
