import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/filter/filter_sheets.dart';
import 'package:museum_brawijaya/core/widgets/filter/filter_widgets.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_history_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/widgets/ticket_history_widgets.dart';

/// Menu samping "Ticket History" -> Histori Tiket: semua pesanan tiket akun ini (Proses / Berhasil / Cancel),
/// dikelompokkan per hari, dengan filter Status, Tanggal, dan Jenis Tiket. Alur sama dengan Riwayat Ulasan.
/// Baris "Proses" (belum dibayar) membuka halaman Payment untuk melanjutkan; selain itu membuka detail tiket.
class TicketHistoryPage extends ConsumerWidget {
  const TicketHistoryPage({super.key});

  void _open(BuildContext context, Order o) {
    if (o.status == OrderStatus.pending) {
      context.go(o.typeKey == kSelfGuidedTypeKey ? AppRoutes.payment : AppRoutes.paymentGuide, extra: o);
    } else {
      context.go(AppRoutes.ticketHistoryDetail, extra: o);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final state = ref.watch(ticketHistoryViewModelProvider);
    final vm = ref.read(ticketHistoryViewModelProvider.notifier);

    Future<void> chooseStatus() async {
      final choice = await showOptionFilterSheet<OrderStatus>(
        context,
        title: lc.t('rv_filter_status'),
        options: [
          FilterOption(OrderStatus.paid, lc.t('th_f_paid')),
          FilterOption(OrderStatus.cancelled, lc.t('th_f_cancelled')),
          FilterOption(OrderStatus.pending, lc.t('th_f_pending')),
        ],
        current: state.status,
      );
      if (choice != null) unawaited(vm.applyStatus(choice.value));
    }

    Future<void> chooseDate() async {
      final choice = await showDateFilterSheet(context, state.date, state.now);
      if (choice != null) unawaited(vm.applyDate(choice.value));
    }

    Future<void> chooseType() async {
      final choice = await showOptionFilterSheet<String>(
        context,
        title: lc.t('th_filter_type'),
        options: [
          FilterOption(kSelfGuidedTypeKey, lc.t('th_type_self')),
          FilterOption(kGuideTypeKey, lc.t('th_type_guide')),
        ],
        current: state.typeKey,
      );
      if (choice != null) unawaited(vm.applyType(choice.value));
    }

    String statusLabel(OrderStatus s) => lc.t(switch (s) {
          OrderStatus.paid => 'th_f_paid',
          OrderStatus.cancelled => 'th_f_cancelled',
          _ => 'th_f_pending',
        });

    final children = <Widget>[];
    for (final day in state.days) {
      children.add(DayHeader(day: day.day, now: state.now, lc: lc));
      for (final o in day.orders) {
        children.add(TicketHistoryCard(order: o, lc: lc, onOpen: () => _open(context, o)));
      }
    }

    return Scaffold(
      backgroundColor: kFilterBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 24, 30, 0),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.pop(),
                        child: const Padding(
                          padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                        ),
                      ),
                    ),
                    Text(lc.t('th_title'), style: AppTextStyles.dash(size: 24, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilterPillBar(
              hasFilter: state.hasFilter,
              onClear: () => unawaited(vm.clearFilters()),
              pills: [
                FilterPillData(label: state.status == null ? lc.t('rv_status') : statusLabel(state.status!), active: state.status != null, onTap: chooseStatus),
                FilterPillData(label: state.date == null ? lc.t('rv_date') : dateRangeLabel(state.date!, lc), active: state.date != null, onTap: chooseDate),
                FilterPillData(
                  label: state.typeKey == null ? lc.t('th_filter_type') : lc.t(state.typeKey == kSelfGuidedTypeKey ? 'th_type_self' : 'th_type_guide'),
                  active: state.typeKey != null,
                  onTap: chooseType,
                ),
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
                      child: TicketHistoryEmptyView(
                        lc: lc,
                        noOrders: state.orders.isEmpty,
                        failed: state.failed && state.orders.isEmpty,
                        onOrder: () => context.go(AppRoutes.orders),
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
