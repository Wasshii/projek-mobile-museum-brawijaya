import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/payment_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/ticket_details_page.dart';

/// FILE PENGGANTI DARURAT. Pakai file ASLI Anda bila masih ada.
/// Pembayaran: QRIS (kode QR + hitung mundur) atau Tunai (tunjukkan ID transaksi ke kasir).
/// Setelah lunas -> otomatis ke Detail Tiket.
class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.order});
  final Order order;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  bool _handled = false;

  Future<void> _onPaid() async {
    final router = GoRouter.of(context); // diambil sebelum halaman ini diganti
    final navigator = Navigator.of(context);
    final order = widget.order;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    unawaited(navigator.pushReplacement(MaterialPageRoute<void>(
      builder: (_) => TicketDetailsPage(order: order, onBack: () => router.go(AppRoutes.dashboard)),
    )));
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.dash(size: 14, weight: FontWeight.w500, color: const Color(0xFF858585))),
            const SizedBox(width: 16),
            Flexible(child: Text(value, textAlign: TextAlign.right, style: AppTextStyles.dash(size: 15, weight: FontWeight.w700))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final order = widget.order;
    final state = ref.watch(paymentViewModelProvider(order));

    ref.listen<PaymentState>(paymentViewModelProvider(order), (previous, next) {
      if (next.isPaid && !_handled) {
        _handled = true;
        unawaited(_onPaid());
      }
    });

    if (state.isPaid) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, size: 96, color: Color(0xFF2ECC40)),
              const SizedBox(height: 20),
              Text(lc.t('success_title'), textAlign: TextAlign.center, style: AppTextStyles.dash(size: 22, weight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }

    final isQr = order.pay == PayType.qr;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(lc.t('pm_title'), style: AppTextStyles.dash(size: 20, weight: FontWeight.w600)),
              const SizedBox(height: 24),
              Text(lc.t('pm_heading'), style: AppTextStyles.dash(size: 26, weight: FontWeight.w700)),
              const SizedBox(height: 24),
              _row(lc.t('pm_ticket_type'), lc.t(order.typeKey)),
              _row(lc.t('pm_total_orders'), '${order.count}'),
              _row(lc.t('pm_name'), order.name),
              _row(lc.t('total_payment'), '${lc.t('currency')} ${formatNumber(order.total)}'),
              const SizedBox(height: 18),
              if (isQr) ...[
                Center(child: QrImageView(data: order.transactionId, size: 220)),
                const SizedBox(height: 12),
                Center(child: Text(formatCountdown(state.secondsLeft), style: AppTextStyles.dash(size: 22, weight: FontWeight.w700))),
                const SizedBox(height: 12),
                Text(lc.t('pm_qr_note'), textAlign: TextAlign.center, style: AppTextStyles.dash(size: 13, weight: FontWeight.w500, color: const Color(0xFF858585))),
              ] else ...[
                Center(child: Text(order.transactionId, style: AppTextStyles.dash(size: 26, weight: FontWeight.w700))),
                const SizedBox(height: 12),
                Text(lc.t('pm_cash_note'), textAlign: TextAlign.center, style: AppTextStyles.dash(size: 13, weight: FontWeight.w500, color: const Color(0xFF858585))),
              ],
              const SizedBox(height: 32),
              Center(
                child: SizedBox(
                  width: 190,
                  child: BlackButton(label: lc.t('pm_cancel'), onTap: () => context.go(AppRoutes.orders), textStyle: AppTextStyles.body()),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
