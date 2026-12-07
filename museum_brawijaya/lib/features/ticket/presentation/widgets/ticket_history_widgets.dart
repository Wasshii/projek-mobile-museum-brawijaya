import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/state_message.dart';
import 'package:museum_brawijaya/core/widgets/filter/filter_widgets.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';

const Color kTicketGreen = Color(0xFF2BE000); // Berhasil
const Color kTicketPending = Color(0xFFFFB400); // Proses (belum dibayar)
const Color kTicketCancelled = Color(0xFFFF2D00); // Cancel

/// Teks status di ujung subjudul kartu.
String orderStatusLabel(OrderStatus s, AppLocalizer lc) => lc.t(switch (s) {
      OrderStatus.pending => 'th_row_pending',
      OrderStatus.cancelled => 'th_row_cancel',
      _ => 'th_row_paid',
    });

Color orderStatusColor(OrderStatus s) => switch (s) {
      OrderStatus.pending => kTicketPending,
      OrderStatus.cancelled => kTicketCancelled,
      _ => kTicketGreen,
    };

/// Kartu satu pesanan: ikon tiket, jenis tiket, "2 Tiket  *  11 November 2026  *  Proses", dan panah.
class TicketHistoryCard extends StatelessWidget {
  const TicketHistoryCard({super.key, required this.order, required this.lc, required this.onOpen});
  final Order order;
  final AppLocalizer lc;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final sub = AppTextStyles.dash(size: 9, weight: FontWeight.w500, color: kFilterGrey);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.fromLTRB(36, 0, 36, 20),
        padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.confirmation_number_rounded, size: 22, color: kTicketGreen),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(lc.t(order.typeKey == kSelfGuidedTypeKey ? 'th_type_self' : 'th_type_guide'), style: AppTextStyles.dash(size: 10, weight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text.rich(TextSpan(style: sub, children: [
                    TextSpan(text: '${order.count} ${lc.t(order.count == 1 ? 'th_ticket_one' : 'th_ticket_many')}  \u2022  ${formatLongDate(order.createdAt, lc.lang)}  \u2022  '),
                    TextSpan(text: orderStatusLabel(order.status, lc), style: sub.copyWith(color: orderStatusColor(order.status), fontWeight: FontWeight.w600)),
                  ])),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan kosong. [noOrders] true = akun belum pernah memesan tiket (ada tombol Order);
/// false = ada pesanan tetapi tidak ada yang cocok dengan filter. [failed] = gagal terhubung ke server
/// (hanya bila benar-benar gagal memuat; lihat TicketHistoryViewModel).
class TicketHistoryEmptyView extends StatelessWidget {
  const TicketHistoryEmptyView({super.key, required this.lc, required this.noOrders, required this.failed, required this.onOrder});
  final AppLocalizer lc;
  final bool noOrders;
  final bool failed;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    if (failed) return StateMessage(title: rv2(lc, 'rv2_conn_title'), subtitle: rv2(lc, 'rv2_conn_sub'));
    if (noOrders) {
      return StateMessage(
        title: rv2(lc, 'rv2_th_title'),
        subtitle: rv2(lc, 'rv2_th_sub'),
        buttonLabel: lc.t('rv_order'),
        onButton: onOrder,
      );
    }
    return StateMessage(title: lc.t('th_no_match'));
  }
}
