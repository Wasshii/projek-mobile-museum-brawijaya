import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/payment_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/ticket_details_page.dart';
import 'package:museum_brawijaya/features/ticket/presentation/widgets/access_code_dialog.dart';

/// Proses pembayaran (Cash / QR) → layar hijau "berhasil" → Detail Tiket.
///
/// Alur waktu:
///  1. Halaman pembayaran tampil sampai pembayaran dianggap berhasil
///     (lama tunggu diatur di [paymentWaitSecondsProvider]; user bisa Cancel).
///     Untuk QR, hitung mundur kedaluwarsa tetap berjalan sendiri.
///  2. Layar hijau naik dari bawah ke tengah.
///  3. Berhenti [holdSeconds] detik di tengah.
///  4. Layar hijau naik ke atas dan menampilkan Detail Tiket.
///
/// Tombol kembali (panah / tombol back HP) sebelum pembayaran selesai: langsung ke dashboard dengan
/// posisi terakhir user (tidak di-reset). Pesanan TIDAK dibatalkan; statusnya tetap "Proses" (pending)
/// dan bisa dilanjutkan lewat Ticket History. Hanya tombol Cancel yang membatalkan pesanan.
///
/// Penghitung waktu & pencatatan pembayaran ada di [PaymentViewModel];
/// widget ini hanya mengurus tampilan dan animasi layar hijau.
class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.order});
  final Order order;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> with SingleTickerProviderStateMixin {
  static const int holdSeconds = 5; // ← layar hijau berhenti di tengah

  bool _panelVisible = false;
  bool _showDetails = false;

  // 0 = di bawah layar, 1 = menutupi layar (tengah), 2 = di atas layar
  late final AnimationController _panel = AnimationController(vsync: this, lowerBound: 0, upperBound: 2, value: 0);

  Order get o => widget.order;
  bool get isQr => o.pay == PayType.qr;

  PaymentViewModel get _vm => ref.read(paymentViewModelProvider(o).notifier);

  @override
  void initState() {
    super.initState();
    // Muat font judul layar hijau lebih awal: kalau baru dimuat saat animasi mulai, awal gerakannya tersendat.
    unawaited(GoogleFonts.pendingFonts([GoogleFonts.montserrat(fontSize: 36, fontWeight: FontWeight.w800)]));
    // Dengarkan status pembayaran. Pertama kali dibaca -> ViewModel dibuat & timer mulai.
    // Saat status menjadi LUNAS -> mulai animasi layar hijau.
    ref.listenManual(paymentViewModelProvider(o).select((s) => s.status), (previous, next) {
      if (next == PaymentStatus.paid) _runSuccess();
    });
  }

  @override
  void dispose() {
    _panel.dispose();
    super.dispose();
  }

  Future<void> _runSuccess() async {
    if (!mounted) return;
    setState(() => _panelVisible = true);
    // Beri satu frame untuk menyiapkan layar hijau (tata letak & cat pertama) sebelum geraknya dimulai,
    // supaya awal animasi tidak tersendat.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await _panel.animateTo(1, duration: const Duration(milliseconds: 600), curve: Curves.easeOutCubic);
    if (!mounted) return;
    setState(() => _showDetails = true); // diganti saat layar tertutup hijau
    await Future.delayed(const Duration(seconds: holdSeconds));
    if (!mounted) return;
    await _panel.animateTo(2, duration: const Duration(milliseconds: 600), curve: Curves.easeInCubic);
    if (!mounted) return;
    setState(() => _panelVisible = false);
    // Setelah animasi selesai: pop up Kode Akses muncul di atas Detail Tiket (tombol Close menutupnya)
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    await showAccessCodeDialog(context, o);
  }

  /// Cancel → pesanan dibatalkan (status "Dibatalkan" di server), kembali ke pilihan jenis tiket (halaman Pesanan)
  Future<void> _cancel() async {
    await _vm.cancel(); // berhenti hitung waktu + pesanan dibatalkan di server
    if (!mounted) return;
    context.go(AppRoutes.orders);
  }

  void _back() {
    if (_panelVisible) return; // diblokir saat animasi berhasil
    if (_showDetails) {
      // Kembali ke dashboard; jika fitur masih terkunci, muncul pop up Kode Akses
      final access = ref.read(accessViewModelProvider.notifier);
      context.go(AppRoutes.dashboard);
      if (!access.isUnlocked) access.requestGate();
    } else {
      // Belum dibayar: berhenti menghitung waktu, tetapi pesanan dibiarkan "Proses" (pending).
      // go ke dashboard menutup halaman Pesanan / Booking / Payment di atasnya; halaman dashboard yang
      // sudah terbuka dipakai lagi, jadi posisi user sebelumnya tidak ter-reset.
      final activity = ref.read(ticketActivityProvider.notifier); // diambil sebelum halaman ditutup
      _vm.stop();
      context.go(AppRoutes.dashboard);
      unawaited(activity.refresh()); // titik merah "belum dibayar" langsung menyala
    }
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(paymentViewModelProvider(o)); // PaymentState
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            if (_showDetails) TicketDetailsPage(order: o, onBack: _back) else _content(lc, vm),
            // Layar hijau dipasang sejak awal (tersembunyi) supaya tata letaknya sudah siap saat dibutuhkan, dan
            // isinya tidak dibangun ulang setiap frame animasi: hanya posisinya yang bergeser (RepaintBoundary).
            Positioned.fill(
              child: Offstage(
                offstage: !_panelVisible,
                child: AnimatedBuilder(
                  animation: _panel,
                  child: RepaintBoundary(child: _SuccessPanel(lc: lc)),
                  builder: (_, child) => FractionalTranslation(translation: Offset(0, 1 - _panel.value), child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizer lc, PaymentState vm) {
    final grey = AppTextStyles.dash(size: 13, weight: FontWeight.w600, color: const Color(0xFF858585));
    Widget info(String label, String value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: grey),
            const SizedBox(height: 2),
            Text(value, style: AppTextStyles.dash(size: 21, weight: FontWeight.w500, height: 1.2)),
          ],
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _back,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                        child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                      ),
                    ),
                  ),
                  Text(lc.t('pm_title'), style: AppTextStyles.dash(size: 22, weight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(lc.t('pm_heading'), style: AppTextStyles.dash(size: 15, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(formatShortDate(o.createdAt, lc.lang),
                style: AppTextStyles.dash(size: 13, weight: FontWeight.w700, color: const Color(0xFF858585))),
            const SizedBox(height: 22),
            Container(height: 1, color: Colors.black),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: info(lc.t('pm_ticket_type'), lc.t(o.typeKey))),
                const SizedBox(width: 12),
                Expanded(child: info(lc.t('pm_total_orders'), '${o.count}')),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: info(lc.t('pay_label'), lc.t(isQr ? 'pay_qr' : 'pay_cash'))),
                const SizedBox(width: 12),
                Expanded(child: info(lc.t('pm_name'), o.name)),
              ],
            ),
            const SizedBox(height: 34),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${lc.t('total_payment')} :', style: AppTextStyles.dash(size: 15, weight: FontWeight.w700)),
                Text('${lc.t('currency')} ${formatNumber(o.total)}',
                    style: AppTextStyles.dash(size: 16, weight: FontWeight.w700, color: const Color(0xFFFF0000))),
              ],
            ),
            if (isQr) ...[
              const SizedBox(height: 24),
              QrImageView(data: o.transactionId, size: 120, padding: EdgeInsets.zero, backgroundColor: Colors.white),
              const SizedBox(height: 22),
              Text(formatCountdown(vm.secondsLeft),
                  style: AppTextStyles.dash(size: 14, weight: FontWeight.w700, color: const Color(0xFFFF0000))),
              const SizedBox(height: 14),
            ] else
              const SizedBox(height: 36),
            SizedBox(
              width: 190,
              child: BlackButton(
                  label: lc.t('pm_cancel'), color: const Color(0xFFFF0000), onTap: _cancel, textStyle: AppTextStyles.dash()),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 270,
              child: Text(
                lc.t(isQr ? 'pm_qr_note' : 'pm_cash_note'),
                textAlign: TextAlign.center,
                style: AppTextStyles.dash(size: 13, weight: FontWeight.w700, color: const Color(0xFF858585), height: 1.3),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

/// Layar hijau "Ticket Payment Successful"
class _SuccessPanel extends StatelessWidget {
  const _SuccessPanel({required this.lc});
  final AppLocalizer lc;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF2BE000),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(angle: -0.35, child: const Icon(Icons.confirmation_number, size: 170, color: Colors.white)),
            const SizedBox(height: 48),
            SizedBox(
              width: 270,
              child: Text(
                lc.t('success_title'),
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
