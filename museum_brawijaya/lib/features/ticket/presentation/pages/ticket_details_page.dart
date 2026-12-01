import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/widgets/access_code_dialog.dart';

/// Detail tiket (setelah pembayaran berhasil, atau dari Riwayat Tiket).
/// Kode akses ada di pop up yang dibuka tombol "Access Code Details";
/// tombol itu HILANG setelah lewat pukul 23.59 hari pemesanan (kode kedaluwarsa).
/// Ikon share (kanan atas) membagikan gambar rincian tiket ke WhatsApp, dll.
class TicketDetailsPage extends ConsumerStatefulWidget {
  const TicketDetailsPage({super.key, required this.order, this.onBack});
  final Order order;

  /// Aksi tombol kembali. Kosong = kembali satu halaman (`context.pop()`).
  final VoidCallback? onBack;

  @override
  ConsumerState<TicketDetailsPage> createState() => _TicketDetailsPageState();
}

class _TicketDetailsPageState extends ConsumerState<TicketDetailsPage> {
  final GlobalKey _shotKey = GlobalKey(); // area yang di-screenshot
  final GlobalKey _shareKey = GlobalKey(); // posisi ikon share (untuk iPad)
  bool _sharing = false;

  Order get order => widget.order;
  VoidCallback get onBack => widget.onBack ?? () => context.pop();

  /// Menambahkan judul "Museum Brawijaya" + bingkai putih di sekitar screenshot
  Future<ui.Image> _compose(ui.Image shot, AppLocalizer lc) async {
    const pad = 60.0;
    const headerH = 200.0;
    final w = shot.width + pad * 2;
    final h = shot.height + headerH + pad;
    final rec = ui.PictureRecorder();
    final c = ui.Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, w, h), ui.Paint()..color = Colors.white);

    void text(String t, TextStyle st, double y) {
      final tp = TextPainter(text: TextSpan(text: t, style: st), textDirection: TextDirection.ltr)..layout(maxWidth: w - pad * 2);
      tp.paint(c, Offset(pad, y));
    }

    text('Museum Brawijaya', AppTextStyles.dash(size: 58, weight: FontWeight.w800), pad);
    text(lc.t('dt_title'), AppTextStyles.dash(size: 40, weight: FontWeight.w600, color: const Color(0xFF858585)), pad + 84);
    c.drawRect(Rect.fromLTWH(pad, headerH - 26, w - pad * 2, 3), ui.Paint()..color = Colors.black);
    c.drawImage(shot, const Offset(pad, headerH), ui.Paint());
    return rec.endRecording().toImage(w.round(), h.round());
  }

  Future<void> _share(AppLocalizer lc) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final shot = await boundary.toImage(pixelRatio: 3);
      final img = await _compose(shot, lc);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final bytes = data!.buffer.asUint8List();

      final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
      final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

      await Share.shareXFiles(
        [XFile.fromData(bytes, mimeType: 'image/png', name: 'tiket-museum-brawijaya.png')],
        fileNameOverrides: const ['tiket-museum-brawijaya.png'],
        text: lc.t('share_text'),
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(lc.t('share_failed')), behavior: SnackBarBehavior.floating));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final o = order;
    final grey = AppTextStyles.dash(size: 13, weight: FontWeight.w600, color: const Color(0xFF858585));
    final value = AppTextStyles.dash(size: 20, weight: FontWeight.w600, height: 1.2);

    Widget field(String label, String val) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(label, style: grey), const SizedBox(height: 2), Text(val, style: value)],
          ),
        );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                        onTap: onBack,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                        ),
                      ),
                    ),
                    Text(lc.t('dt_title'), style: AppTextStyles.dash(size: 22, weight: FontWeight.w600)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        key: _shareKey,
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _share(lc),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                          child: AnimatedOpacity(
                            opacity: _sharing ? 0.4 : 1,
                            duration: const Duration(milliseconds: 200),
                            child: const Icon(Icons.share_outlined, size: 24, color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              RepaintBoundary(
                key: _shotKey,
                child: Container(
                  color: Colors.white,
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  field(lc.t('pm_name'), o.name),
                  field(lc.t('pm_ticket_type'), lc.t(o.typeKey)),
                  field(lc.t('dt_total'), '${o.count}'),
                  field(lc.t('dt_paytype'), lc.t(o.pay == PayType.cash ? 'pay_cash' : 'pay_qr')),
                  field(lc.t('dt_total_pay'), '${lc.t('currency')} ${formatNumber(o.total)}'),
                  field(lc.t('dt_status'), lc.t(o.status == OrderStatus.cancelled ? 'dt_status_cancel' : 'dt_status_ok')),
                  field(lc.t('dt_order_date'), formatLongDate(o.createdAt, lc.lang)),
                  field(lc.t('dt_trx'), o.transactionId),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Tombol kode akses hanya muncul sampai pukul 23.59 pada hari pemesanan
              if (order.isAccessActiveAt(ref.watch(clockProvider)()))
              Center(
                child: GestureDetector(
                  onTap: () => showAccessCodeDialog(context, o),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(24)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(lc.t('ac_button'), style: AppTextStyles.dash(size: 15, weight: FontWeight.w600, color: Colors.white)),
                        const SizedBox(width: 12),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
