import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/utils/input_formatters.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/booking_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/widgets/booking_confirm_sheet.dart';

/// Form pemesanan tiket: mandiri (Self-Guided Booking) atau pemandu ([guide] = true).
/// Data & aturan form ada di [BookingViewModel]; widget ini hanya tampilan.
class SelfGuidedBookingPage extends ConsumerStatefulWidget {
  const SelfGuidedBookingPage({super.key, this.guide = false});

  /// true = Tiket Pemandu (Guide): harga per tiket + biaya pemandu.
  final bool guide;

  @override
  ConsumerState<SelfGuidedBookingPage> createState() => _SelfGuidedBookingPageState();
}

class _SelfGuidedBookingPageState extends ConsumerState<SelfGuidedBookingPage> {
  static const int maxDigits = 3; // ← maksimal 999 tiket

  final _ctrl = TextEditingController();
  bool _countError = false;
  bool _payError = false;
  int _shake = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Jenis tiket diatur setelah frame pertama (provider tidak boleh diubah saat widget dibangun).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(bookingViewModelProvider.notifier).setGuide(guide: widget.guide);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _select(PayType t) {
    HapticFeedback.selectionClick();
    ref.read(bookingViewModelProvider.notifier).selectPayment(t);
    setState(() => _payError = false);
  }

  Future<void> _next(AppLocalizer lc) async {
    if (_busy) return;
    final vm = ref.read(bookingViewModelProvider.notifier);
    final form = ref.read(bookingViewModelProvider); // isian saat ini
    FocusScope.of(context).unfocus();
    final noCount = !form.hasCount;
    final noPay = !form.hasPayment;
    if (noCount || noPay) {
      setState(() {
        _countError = noCount;
        _payError = noPay;
        _shake++;
      });
      HapticFeedback.lightImpact();
      return;
    }
    final ok = await showBookingConfirm(
      context,
      type: lc.t(form.typeKey),
      count: form.count,
      payment: lc.t(form.pay == PayType.cash ? 'pay_cash' : 'pay_qr'),
      total: '${lc.t('currency')} ${formatNumber(form.total)}',
    );
    if (ok != true || !mounted) return;

    _busy = true;
    final Order order;
    try {
      order = await vm.createOrder(); // pesanan dibuat oleh repository (nanti: server)
    } on Exception {
      _busy = false;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(lc.t('error_generic'))));
      return;
    }
    _busy = false;
    if (!mounted) return;
    context.go(widget.guide ? AppRoutes.paymentGuide : AppRoutes.payment, extra: order);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(bookingViewModelProvider); // BookingState
    final labelStyle = AppTextStyles.dash(size: 15, weight: FontWeight.w500);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => context.pop(), // kembali ke pilihan jenis tiket
                                child: const Padding(
                                  padding: EdgeInsets.only(right: 20, top: 8, bottom: 8),
                                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                                ),
                              ),
                              Expanded(child: Text(lc.t(widget.guide ? kGuideTypeKey : 'booking_title'), style: AppTextStyles.dash(size: 22, weight: FontWeight.w600))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(lc.t(widget.guide ? 'booking_guide_sub' : 'booking_sub'), style: AppTextStyles.dash(size: 24, color: const Color(0xFF858585))),
                        const SizedBox(height: 32),

                        // ---- Jumlah tiket ----
                        Text(lc.t('tickets_label'), style: labelStyle),
                        const SizedBox(height: 10),
                        InputBox(
                          controller: _ctrl,
                          errorText: _countError ? lc.t('tickets_empty') : null,
                          shakeTrigger: _shake,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            MinOneFormatter(), // 0 → 1
                            LengthLimitingTextInputFormatter(maxDigits),
                          ],
                          onChanged: (text) {
                            ref.read(bookingViewModelProvider.notifier).setCountText(text);
                            if (ref.read(bookingViewModelProvider).count > 0 && _countError) {
                              setState(() => _countError = false);
                            }
                          },
                        ),
                        const SizedBox(height: 22),

                        // ---- Jenis pembayaran ----
                        Text(lc.t('pay_label'), style: labelStyle),
                        const SizedBox(height: 10),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          alignment: Alignment.topLeft,
                          child: _payError
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.warning_amber_rounded, color: kErrorColor, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(lc.t('pay_empty'), style: AppTextStyles.body(size: 14, color: kErrorColor))),
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        _PayOption(label: lc.t('pay_cash'), selected: vm.pay == PayType.cash, onTap: () => _select(PayType.cash)),
                        const SizedBox(height: 16),
                        _PayOption(label: lc.t('pay_qr'), selected: vm.pay == PayType.qr, onTap: () => _select(PayType.qr)),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // ---- Total pembayaran (merah, berubah mengikuti jumlah tiket) ----
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${lc.t('total_payment')} :', style: labelStyle),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: vm.total.toDouble()),
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                        builder: (_, v, __) => Text(
                          '${lc.t('currency')} ${formatNumber(v.round())}',
                          style: AppTextStyles.dash(size: 15, color: const Color(0xFFFF0000)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                BlackButton(label: lc.t('next'), onTap: () => _next(lc), textStyle: AppTextStyles.body()),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pilihan pembayaran: saat dipilih berubah hitam + ikon centang hijau muncul.
class _PayOption extends StatefulWidget {
  const _PayOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  State<_PayOption> createState() => _PayOptionState();
}

class _PayOptionState extends State<_PayOption> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: sel ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.black, width: 2.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: AppTextStyles.dash(size: 15, weight: FontWeight.w500, color: sel ? Colors.white : Colors.black),
                  child: Text(widget.label),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: FadeTransition(opacity: anim, child: child)),
                child: sel
                    ? const Icon(Icons.check_circle_outline_rounded, key: ValueKey('on'), color: Color(0xFF2BFF00), size: 30)
                    : const SizedBox(key: ValueKey('off'), width: 30, height: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
