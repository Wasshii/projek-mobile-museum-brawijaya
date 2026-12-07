import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// Invoice / bukti pemesanan tiket ("Detail Tiket"): dipakai setelah pembayaran (berhasil atau dibatalkan)
/// dan dari Riwayat Tiket.
/// - Berhasil: ikon centang hijau, kartu tiket, kartu "Akses Kode" (+ ikon salin), dan ringkasan pesanan.
/// - Dibatalkan: ikon silang merah, kartu tiket, ringkasan pesanan. TANPA kode akses (kode hanya untuk pembayaran berhasil).
/// - Nama pemesan = nama akun yang didaftarkan (server mengisinya dari data registrasi).
/// Ikon share (kanan atas) tetap membagikan gambar rincian tiket.
class TicketDetailsPage extends ConsumerStatefulWidget {
  const TicketDetailsPage({super.key, required this.order, this.onBack, this.toDashboardOnBack = false});
  final Order order;

  /// Aksi tombol kembali. Kosong = kembali satu halaman (`context.pop()`).
  final VoidCallback? onBack;

  /// true = panah kembali (dan tombol kembali sistem) menuju Dashboard. Dipakai setelah pembayaran dibatalkan.
  final bool toDashboardOnBack;

  @override
  ConsumerState<TicketDetailsPage> createState() => _TicketDetailsPageState();
}

class _TicketDetailsPageState extends ConsumerState<TicketDetailsPage> {
  static const Color _bg = Color(0xFFEEEEEE);
  static const Color _green = Color(0xFF39FF14);
  static const Color _grey = Color(0xFF858585);

  final GlobalKey _shotKey = GlobalKey(); // area yang di-screenshot
  final GlobalKey _shareKey = GlobalKey(); // posisi ikon share (untuk iPad)
  bool _sharing = false;

  Order get order => widget.order;

  void _goBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (widget.toDashboardOnBack) {
      context.go(AppRoutes.dashboard);
    } else {
      context.pop();
    }
  }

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

  Future<void> _copyCode(AppLocalizer lc) async {
    await Clipboard.setData(ClipboardData(text: order.accessCode));
    if (!mounted) return;
    unawaited(showBlurNotice(context, rv2(lc, 'rv2_copied')));
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final o = order;
    final paid = o.status == OrderStatus.paid;
    final cancelled = o.status == OrderStatus.cancelled;

    // Kepala invoice mengikuti status pesanan
    final Color headColor;
    final IconData headIcon;
    final String headTitle;
    final String headSub;
    final String statusText;
    switch (o.status) {
      case OrderStatus.paid:
        headColor = _green;
        headIcon = Icons.check_rounded;
        headTitle = rv2(lc, 'rv2_dt_ok');
        headSub = rv2(lc, 'rv2_dt_ok_sub');
        statusText = rv2(lc, 'rv2_st_ok');
      case OrderStatus.cancelled:
        headColor = const Color(0xFFFF0000);
        headIcon = Icons.close_rounded;
        headTitle = rv2(lc, 'rv2_dt_cancel');
        headSub = rv2(lc, 'rv2_dt_cancel_sub');
        statusText = rv2(lc, 'rv2_st_cancel');
      case OrderStatus.failed:
        headColor = const Color(0xFFFF0000);
        headIcon = Icons.close_rounded;
        headTitle = rv2(lc, 'rv2_dt_failed');
        headSub = rv2(lc, 'rv2_dt_failed_sub');
        statusText = rv2(lc, 'rv2_st_failed');
      case OrderStatus.pending:
        headColor = const Color(0xFFFFA000);
        headIcon = Icons.hourglass_bottom_rounded;
        headTitle = rv2(lc, 'rv2_dt_pending');
        headSub = rv2(lc, 'rv2_dt_pending_sub');
        statusText = rv2(lc, 'rv2_st_pending');
    }

    // Kode akses hanya untuk pembayaran BERHASIL dan hanya sampai pukul 23.59 hari pemesanan
    final showCode = paid && o.isAccessActiveAt(ref.watch(clockProvider)());
    final date = '${formatLongDate(o.createdAt, lc.lang)}, ${_two(o.createdAt.hour)}:${_two(o.createdAt.minute)}';
    final name = o.name.isNotEmpty ? o.name : ref.watch(currentUserNameProvider);

    Widget card({required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 24)}) => Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: child,
        );

    Widget sumRow(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.dash(size: 12, weight: FontWeight.w500, color: _grey)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(value, textAlign: TextAlign.right, style: AppTextStyles.dash(size: 12.5, weight: FontWeight.w500)),
              ),
            ],
          ),
        );

    return PopScope(
      canPop: !widget.toDashboardOnBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: SizedBox(
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _goBack,
                            child: const Padding(
                              padding: EdgeInsets.only(right: 16, top: 8, bottom: 8),
                              child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                            ),
                          ),
                        ),
                        Text(lc.t('dt_title'), style: AppTextStyles.dash(size: 22, weight: FontWeight.w700)),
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
                ),
                RepaintBoundary(
                  key: _shotKey,
                  child: Container(
                    color: _bg,
                    padding: const EdgeInsets.fromLTRB(14, 36, 14, 24),
                    child: Column(
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(color: headColor, shape: BoxShape.circle),
                          child: Icon(headIcon, size: 52, color: Colors.white),
                        ),
                        const SizedBox(height: 22),
                        Text(headTitle, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 24, weight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Text(headSub, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 16, weight: FontWeight.w500, color: _grey, height: 1.3)),
                        const SizedBox(height: 56),
                        // Kartu tiket
                        card(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
                          child: Row(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(18)),
                                child: const Icon(Icons.confirmation_number, size: 38, color: Color(0xFF2BE600)),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(rv2(lc, 'rv2_dt_type'), style: AppTextStyles.dash(size: 11.5, weight: FontWeight.w500, color: _grey)),
                                    const SizedBox(height: 4),
                                    Text(lc.t(o.typeKey), style: AppTextStyles.dash(size: 17, weight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              Text('x ${o.count}', style: AppTextStyles.dash(size: 12, weight: FontWeight.w600)),
                              const SizedBox(width: 22),
                              Text('Rp . ${formatNumber(o.total)}', style: AppTextStyles.dash(size: 12.5, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        // Kartu kode akses (hanya pembayaran berhasil)
                        if (showCode) ...[
                          const SizedBox(height: 18),
                          card(
                            padding: const EdgeInsets.fromLTRB(24, 0, 20, 0),
                            child: SizedBox(
                              height: 58,
                              child: Row(
                                children: [
                                  Text(rv2(lc, 'rv2_dt_code'), style: AppTextStyles.dash(size: 14.5, weight: FontWeight.w500)),
                                  const Spacer(),
                                  Flexible(
                                    child: Text(o.accessCode, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 14.5, weight: FontWeight.w500)),
                                  ),
                                  const SizedBox(width: 14),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _copyCode(lc),
                                    child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.content_copy_outlined, size: 22, color: Colors.black)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        // Ringkasan pesanan
                        card(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rv2(lc, 'rv2_dt_summary'), style: AppTextStyles.dash(size: 16, weight: FontWeight.w500)),
                              const SizedBox(height: 32),
                              sumRow(rv2(lc, 'rv2_dt_name'), name),
                              sumRow(rv2(lc, 'rv2_dt_date'), date),
                              sumRow(rv2(lc, 'rv2_dt_status'), statusText),
                              if (!cancelled) sumRow(rv2(lc, 'rv2_dt_paytype'), rv2(lc, o.pay == PayType.cash ? 'rv2_pay_cash' : 'rv2_pay_qr')),
                              sumRow(rv2(lc, 'rv2_dt_id'), o.transactionId),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
