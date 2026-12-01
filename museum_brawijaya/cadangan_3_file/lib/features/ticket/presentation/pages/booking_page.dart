import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/booking_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/widgets/booking_confirm_sheet.dart';

/// FILE PENGGANTI DARURAT. Pakai file ASLI Anda bila masih ada.
/// Form pemesanan Tiket Mandiri: jumlah tiket + cara bayar -> ringkasan -> pembayaran.
class SelfGuidedBookingPage extends ConsumerStatefulWidget {
  const SelfGuidedBookingPage({super.key});

  @override
  ConsumerState<SelfGuidedBookingPage> createState() => _SelfGuidedBookingPageState();
}

class _SelfGuidedBookingPageState extends ConsumerState<SelfGuidedBookingPage> {
  final _countCtrl = TextEditingController();
  String? _countError;
  String? _payError;
  bool _busy = false;

  @override
  void dispose() {
    _countCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final state = ref.read(bookingViewModelProvider);
    setState(() {
      _countError = state.hasCount ? null : 'tickets_empty';
      _payError = state.hasPayment ? null : 'pay_empty';
    });
    if (!state.isValid) return;

    final lc = ref.read(languageProvider);
    final ok = await showBookingConfirm(
      context,
      type: lc.t('booking_title'),
      count: state.count,
      payment: lc.t(state.pay == PayType.qr ? 'pay_qr' : 'pay_cash'),
      total: '${lc.t('currency')} ${formatNumber(state.total)}',
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final order = await ref.read(bookingViewModelProvider.notifier).createOrder();
      if (!mounted) return;
      context.go(AppRoutes.payment, extra: order);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _payError = 'error_generic';
      });
    }
  }

  Widget _payChip(String label, PayType type, PayType? selected) {
    final on = selected == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(bookingViewModelProvider.notifier).selectPayment(type);
          setState(() => _payError = null);
        },
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.black, width: 1.5),
          ),
          child: Text(label, style: AppTextStyles.dash(size: 15, weight: FontWeight.w600, color: on ? Colors.white : Colors.black)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final state = ref.watch(bookingViewModelProvider);
    final errorStyle = AppTextStyles.body(size: 12.5, color: const Color(0xFFD32F2F));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.go(AppRoutes.orders),
                child: const Padding(
                  padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                ),
              ),
              const SizedBox(height: 24),
              Text(lc.t('booking_title'), style: AppTextStyles.dash(size: 28, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text(lc.t('booking_sub'), style: AppTextStyles.dash(size: 14, weight: FontWeight.w500, color: const Color(0xFF858585))),
              const SizedBox(height: 32),
              InputBox(
                controller: _countCtrl,
                label: lc.t('tickets_label'),
                errorText: _countError == null ? null : lc.t(_countError!),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                onChanged: (text) {
                  ref.read(bookingViewModelProvider.notifier).setCountText(text);
                  if (_countError != null && text.isNotEmpty) setState(() => _countError = null);
                },
              ),
              const SizedBox(height: 26),
              Text(lc.t('pay_label'), style: AppTextStyles.dash(size: 15, weight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _payChip(lc.t('pay_cash'), PayType.cash, state.pay),
                  const SizedBox(width: 14),
                  _payChip(lc.t('pay_qr'), PayType.qr, state.pay),
                ],
              ),
              if (_payError != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(lc.t(_payError!), style: errorStyle)),
              const SizedBox(height: 30),
              Text('${lc.t('total_payment')} :', style: AppTextStyles.dash(size: 15, weight: FontWeight.w500, color: const Color(0xFF858585))),
              const SizedBox(height: 4),
              Text('${lc.t('currency')} ${formatNumber(state.total)}', style: AppTextStyles.dash(size: 26, weight: FontWeight.w700)),
              const SizedBox(height: 36),
              Center(
                child: SizedBox(
                  width: 190,
                  child: BlackButton(label: lc.t('confirm'), onTap: _submit, textStyle: AppTextStyles.body()),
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
