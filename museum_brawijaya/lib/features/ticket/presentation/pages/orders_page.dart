import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/nav_icons.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';

const Color _bg = Color(0xFFEEEEEE);
const Color _green = Color(0xFFAEC62C);

/// Halaman Orders: "Pilih Jenis Tiket Anda" -> Tiket Mandiri lalu Tiket Guide. Setiap kartu putih memuat lencana harga,
/// judul, keterangan, ikon orang di kanan, dan tombol Order hitam. Harga dan perhitungan tidak berubah ([TicketPricing]).
class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  String _price(AppLocalizer lc, String key, int amount) => lc.t(key).replaceAll('{price}', formatNumber(amount));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.pop(), // kembali ke dashboard
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(10, 8, 16, 8),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                        ),
                      ),
                    ),
                    Text(lc.t('orders_title'), style: AppTextStyles.dash(size: 24, weight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(lc.t('ord_pick_title'), style: AppTextStyles.dash(size: 20, weight: FontWeight.w700)),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  lc.t('ord_pick_sub'),
                  style: AppTextStyles.dash(size: 15.5, weight: FontWeight.w500, color: const Color(0xFF8A8A8A), height: 1.25),
                ),
              ),
              const SizedBox(height: 24),
              _TicketCard(
                price: _price(lc, 'ord_self_price', TicketPricing.selfGuided),
                title: lc.t('ord_self_title'),
                desc: lc.t('ord_self_desc'),
                buttonLabel: lc.t('ord_order'),
                icons: 1,
                onOrder: () => context.go(AppRoutes.booking),
              ),
              const SizedBox(height: 40),
              _TicketCard(
                price: _price(lc, 'ord_guide_price', TicketPricing.guideExtra),
                title: lc.t('ord_guide_title'),
                desc: lc.t('ord_guide_desc'),
                buttonLabel: lc.t('ord_order'),
                icons: 2,
                onOrder: () => context.go(AppRoutes.bookingGuide),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.price, required this.title, required this.desc, required this.buttonLabel, required this.icons, required this.onOrder});
  final String price;
  final String title;
  final String desc;
  final String buttonLabel;
  final int icons; // jumlah ikon orang (Guide 2, Mandiri 1)
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 27),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // harga
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(15)),
            child: Text(price, style: AppTextStyles.dash(size: 11, weight: FontWeight.w700, color: Colors.white)),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.dash(size: 21, weight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      Text(desc, style: AppTextStyles.dash(size: 9.5, weight: FontWeight.w500, color: const Color(0xFF858585), height: 1.45)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [for (var i = 0; i < icons; i++) const NavIcon(kind: NavIconKind.profile, color: Colors.black, size: 56)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _OrderButton(label: buttonLabel, onTap: onOrder),
        ],
      ),
    );
  }
}

class _OrderButton extends StatefulWidget {
  const _OrderButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_OrderButton> createState() => _OrderButtonState();
}

class _OrderButtonState extends State<_OrderButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(28)),
          child: Text(widget.label, style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }
}
