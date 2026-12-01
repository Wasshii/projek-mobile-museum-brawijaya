import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/widgets/history_widgets.dart';

const Color _navy = Color(0xFF1B1B2B);

/// Detail benda sejarah: foto benda di atas latar foto yang sama (blur + gelap), judul, lalu kartu
/// berisi tab Cerita (sejarah) / Identitas. Ikon di kartu melebarkannya hampir sepenuh layar
/// (foto dan judul memudar ke atas), dan ikon yang sama mengecilkannya lagi.
///
/// Status simpan dibaca dari savedItemsViewModelProvider (dipakai bersama daftar & Koleksi Tersimpan).
class HistoryDetailPage extends ConsumerStatefulWidget {
  const HistoryDetailPage({super.key, required this.item});
  final HistoryItem item;

  @override
  ConsumerState<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends ConsumerState<HistoryDetailPage> {
  static const Duration _anim = Duration(milliseconds: 480);

  final _scroll = ScrollController(); // gulir teks di dalam kartu
  final _page = ScrollController(); // gulir seluruh halaman
  int _tab = 0; // 0 = Cerita, 1 = Identitas
  bool _expanded = false;
  double _dragDown = 0; // jarak tarik ke bawah pada garis pegangan

  HistoryItem get item => widget.item;

  @override
  void dispose() {
    _scroll.dispose();
    _page.dispose();
    super.dispose();
  }

  void _setTab(int t) {
    if (t == _tab) return;
    setState(() => _tab = t);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Melebarkan / mengecilkan kartu; halaman kembali ke posisi atas supaya kartu tampil penuh.
  void _toggleExpanded() {
    setState(() => _expanded = !_expanded);
    if (_page.hasClients) {
      _page.animateTo(0, duration: _anim, curve: Curves.easeInOutCubic);
    }
  }

  /// Simpan / hapus (lewat ViewModel -> repository), lalu pop up blur + centang 3 detik.
  Future<void> _toggleSaved() async {
    final nowSaved =
        await ref.read(savedItemsViewModelProvider.notifier).toggle(item.id);
    if (!mounted) return;
    unawaited(showBlurNotice(
        context,
        ref
            .read(languageProvider)
            .t(nowSaved ? 'hist_saved' : 'hist_removed')));
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final saved = ref.watch(savedItemsViewModelProvider).contains(item.id);
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final topBarBottom =
        media.padding.top + 12 + 44; // bawah baris tombol kembali / simpan
    final photoSize = (width * 0.62).clamp(180.0, 260.0);
    final text = _tab == 0 ? item.story : item.identity;

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, box) {
          final viewportH = box.maxHeight;
          // Tinggi kartu: ringkas = sekitar 42% layar; melebar = hampir sepenuh layar di bawah tombol atas
          final collapsedH = (viewportH * 0.42).clamp(300.0, 420.0);
          // Saat melebar, kartu memberi jarak dari tombol atas (tidak menempel) dan dari dasar layar
          final expandedH = viewportH - topBarBottom - 40 - 36;

          return Stack(
            fit: StackFit.expand,
            children: [
              // ---------- Latar: foto benda diperbesar, blur, digelapkan ----------
              HistoryImage(item.image),
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.72)),
              ),

              // ---------- Isi halaman: bisa digulir mulus ke atas / bawah (tanpa penunjuk gulir) ----------
              // Judul panjang tampil seluruhnya; kartu Cerita / Identitas bisa digulir naik ke layar.
              SingleChildScrollView(
                controller: _page,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(top: topBarBottom, bottom: 28),
                child: Column(
                  children: [
                    // Foto + judul + kategori: mengecil habis saat kartu melebar
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: _expanded ? 0 : 1),
                      duration: _anim,
                      curve: Curves.easeInOutCubic,
                      builder: (_, v, child) => ClipRect(
                        child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: v,
                            child: Opacity(opacity: v, child: child)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 34),
                          Hero(
                            tag: historyPhotoHeroTag(item.id),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: SizedBox(
                                  width: photoSize,
                                  height: photoSize,
                                  child: HistoryImage(item.image)),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            // Tanpa batas baris: judul sepanjang apa pun tampil seluruhnya
                            child: Text(item.name,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.dash(
                                    size: 28,
                                    weight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.25)),
                          ),
                          const SizedBox(height: 10),
                          Text(historySubtitle(item, lc),
                              style: AppTextStyles.dash(
                                  size: 18,
                                  weight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.55))),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),

                    // ---------- Kartu Cerita / Identitas ----------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: AnimatedContainer(
                            duration: _anim,
                            curve: Curves.easeInOutCubic,
                            height: _expanded ? expandedH : collapsedH,
                            color: _expanded
                                ? const Color(0xFF555555)
                                    .withValues(alpha: 0.55)
                                : const Color(0xFF3A3A3A),
                            padding: EdgeInsets.fromLTRB(
                                26, _expanded ? 44 : 26, 22, 20),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        _TabChip(
                                            label: lc.t('hist_tab_story'),
                                            selected: _tab == 0,
                                            onTap: () => _setTab(0)),
                                        const SizedBox(width: 14),
                                        _TabChip(
                                            label: lc.t('hist_tab_identity'),
                                            selected: _tab == 1,
                                            onTap: () => _setTab(1)),
                                        const Spacer(),
                                        _CircleButton(
                                          icon: _expanded
                                              ? Icons.close_fullscreen_rounded
                                              : Icons.open_in_full_rounded,
                                          onTap: _toggleExpanded,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 22),
                                    Expanded(
                                      child: ScrollbarTheme(
                                        data: const ScrollbarThemeData(
                                          thumbColor:
                                              WidgetStatePropertyAll(_navy),
                                          thickness: WidgetStatePropertyAll(6),
                                          radius: Radius.circular(3),
                                        ),
                                        child: Scrollbar(
                                          controller: _scroll,
                                          thumbVisibility: true,
                                          child: SingleChildScrollView(
                                            controller: _scroll,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            padding: const EdgeInsets.only(
                                                right: 22),
                                            child: AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 220),
                                              child: Text(
                                                text.isEmpty ? '-' : text,
                                                key: ValueKey(_tab),
                                                style: AppTextStyles.dash(
                                                    size: 19,
                                                    weight: FontWeight.w400,
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.85),
                                                    height: 1.4),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // Garis pegangan: tarik dari atas ke bawah untuk mengecilkan (selain ikon di kanan atas)
                                Positioned(
                                  top: -44,
                                  left: -26,
                                  right: -22,
                                  height: 56,
                                  child: IgnorePointer(
                                    ignoring: !_expanded,
                                    child: AnimatedOpacity(
                                      opacity: _expanded ? 1 : 0,
                                      duration: _anim,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onVerticalDragUpdate: (d) =>
                                            _dragDown += d.delta.dy,
                                        onVerticalDragEnd: (d) {
                                          final fling =
                                              (d.primaryVelocity ?? 0) > 300;
                                          if (_expanded &&
                                              (_dragDown > 40 || fling)) {
                                            _toggleExpanded();
                                          }
                                          _dragDown = 0;
                                        },
                                        child: Align(
                                          alignment: const Alignment(0, 0.15),
                                          child: Container(
                                              width: 58,
                                              height: 4,
                                              decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.55),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          2))),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- Tombol kembali & simpan (tetap di atas saat halaman digulir) ----------
              Positioned(
                top: media.padding.top + 12,
                left: 32,
                right: 32,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircleButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        size: 44,
                        iconSize: 22,
                        onTap: () => context.pop()),
                    _CircleButton(
                        icon: saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 44,
                        iconSize: 24,
                        onTap: _toggleSaved),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
            color: selected ? kHistoryGreen : _navy,
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: AppTextStyles.dash(
                size: 11,
                weight: FontWeight.w700,
                color: selected ? Colors.black : Colors.white)),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton(
      {required this.icon,
      required this.onTap,
      this.size = 44,
      this.iconSize = 22});
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: _navy, shape: BoxShape.circle),
        child: Icon(icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}
