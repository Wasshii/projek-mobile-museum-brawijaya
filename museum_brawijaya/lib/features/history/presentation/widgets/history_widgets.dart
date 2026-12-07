import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/revisi_strings.dart';
import 'package:museum_brawijaya/core/network/api_config.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/pager_bar.dart';
import 'package:museum_brawijaya/core/widgets/state_message.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/browse_state.dart';
import 'package:museum_brawijaya/features/history/presentation/widgets/history_skeleton.dart';

const Color kHistoryBg = Color(0xFFEEEEEE);
const Color kHistoryGreen = Color(0xFFC8DC5A);
const Color kHistorySubGrey = Color(0xFF858585);

/// Warna kotak pencarian / tombol kategori di halaman bertema gelap (Koleksi).
const Color kHistoryDarkField = Color(0xFF1E1E2A);

/// Tag Hero foto benda (daftar -> detail).
String historyPhotoHeroTag(String id) => 'history-photo-$id';

/// Teks kecil di bawah nama benda: "Kendaraan • 1948" (tahun dilewati bila kosong).
String historySubtitle(HistoryItem item, AppLocalizer lc) {
  final category = item.category != null ? lc.t(item.category!.labelKey) : (item.categoryLabel ?? '');
  return [category, if (item.year != null) '${item.year}'].where((e) => e.isNotEmpty).join('  \u2022  ');
}

/// Foto benda: file contoh (assets), URL penuh, atau path server ("/uploads/koleksi/xx.jpg").
class HistoryImage extends StatelessWidget {
  const HistoryImage(this.image, {super.key, this.fit = BoxFit.cover});
  final String image;
  final BoxFit fit;

  Widget _placeholder() => Container(
        color: const Color(0xFF8A8A8A),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Color(0xFFD0D0D0), size: 32),
      );

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) return _placeholder();
    if (image.startsWith('http') || image.startsWith('/')) {
      final url = image.startsWith('http') ? image : '${ApiConfig.baseUrl}$image';
      return Image.network(url, fit: fit, errorBuilder: (_, __, ___) => _placeholder());
    }
    return Image.asset('$kHistoryImageDir$image', fit: fit, errorBuilder: (_, __, ___) => _placeholder());
  }
}

/// Kolom pencarian putih berbentuk pil.
class HistorySearchField extends StatelessWidget {
  const HistorySearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.showClear,
    required this.onChanged,
    required this.onClear,
    this.dark = false,
  });
  final TextEditingController controller;
  final String hint;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: dark ? kHistoryDarkField : Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: dark ? Colors.white : Colors.black, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              textInputAction: TextInputAction.search,
              cursorColor: dark ? Colors.white : Colors.black,
              style: AppTextStyles.dash(size: 13, weight: FontWeight.w500, color: dark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppTextStyles.dash(size: 11, weight: FontWeight.w500, color: kHistorySubGrey),
              ),
            ),
          ),
          if (showClear)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClear,
              child: Padding(padding: const EdgeInsets.only(left: 8), child: Icon(Icons.close_rounded, size: 18, color: dark ? Colors.white : Colors.black)),
            ),
        ],
      ),
    );
  }
}

/// Tombol bulat putih di kanan pencarian untuk membuka Koleksi Tersimpan (titik merah bila ada simpanan baru).
class SavedCollectionButton extends StatelessWidget {
  const SavedCollectionButton({super.key, required this.showDot, required this.onTap});
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.inbox_outlined, size: 24, color: Colors.black),
          ),
          if (showDot)
            Positioned(
              right: 1,
              top: 1,
              child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFFF0000), shape: BoxShape.circle)),
            ),
        ],
      ),
    );
  }
}

/// Tombol kategori (bisa digeser ke samping): terpilih = hijau, lainnya = putih.
class HistoryCategoryChips extends StatelessWidget {
  const HistoryCategoryChips({super.key, required this.lc, required this.selected, required this.onSelected, this.dark = false});
  final bool dark;
  final AppLocalizer lc;
  final HistoryCategory? selected; // null = Semua
  final ValueChanged<HistoryCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 30, right: 20),
        children: [
          _Chip(label: lc.t('hist_all'), selected: selected == null, dark: dark, onTap: () => onSelected(null)),
          for (final c in HistoryCategory.values) _Chip(label: lc.t(c.labelKey), selected: selected == c, dark: dark, onTap: () => onSelected(c)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap, this.dark = false});
  final bool dark;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: selected ? kHistoryGreen : (dark ? kHistoryDarkField : Colors.white), borderRadius: BorderRadius.circular(15)),
          child: Text(label, style: AppTextStyles.dash(size: 11, weight: FontWeight.w700, color: dark ? (selected ? Colors.black : Colors.white) : (selected ? Colors.white : Colors.black))),
        ),
      ),
    );
  }
}

/// Satu baris benda: foto, nama, kategori + tahun, ikon simpan, dan panah ke detail.
class HistoryRow extends StatelessWidget {
  const HistoryRow({super.key, required this.item, required this.saved, required this.lc, required this.onSave, required this.onOpen, this.dark = false});
  final bool dark;
  final HistoryItem item;
  final bool saved;
  final AppLocalizer lc;
  final VoidCallback onSave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 19),
        child: Row(
          children: [
            // Hero: foto mengecil / membesar mulus saat berpindah ke halaman detail
            Hero(
              tag: historyPhotoHeroTag(item.id),
              child: ClipRRect(borderRadius: BorderRadius.circular(18), child: SizedBox(width: 64, height: 64, child: HistoryImage(item.image))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 12, weight: FontWeight.w700, color: dark ? Colors.white : Colors.black)),
                  const SizedBox(height: 6),
                  Text(historySubtitle(item, lc), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 11, weight: FontWeight.w500, color: kHistorySubGrey)),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSave,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 22, color: dark ? Colors.white : Colors.black),
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: dark ? kHistoryDarkField : Colors.white, shape: BoxShape.circle),
              child: Icon(Icons.chevron_right_rounded, size: 20, color: dark ? Colors.white : Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan kosong. [noMatch] false = belum ada koleksi (teks saja); true = tidak ada yang cocok (ikon cari + teks).
class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({super.key, required this.message, this.noMatch = false, this.dark = false});
  final bool dark;
  final String message;
  final bool noMatch;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 50),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (noMatch) ...[
              Icon(Icons.search_rounded, size: 96, color: dark ? Colors.white : Colors.black),
              const SizedBox(height: 36),
            ],
            Text(message, textAlign: TextAlign.center, style: AppTextStyles.dash(size: 15, weight: FontWeight.w500, color: dark ? Colors.white : Colors.black, height: 1.35)),
          ],
        ),
      ),
    );
  }
}

/// Kerangka halaman daftar benda yang dipakai bersama oleh "Lihat Histori" dan "Koleksi Tersimpan":
/// judul + panah kembali, pencarian, tombol kategori, daftar 10 benda per halaman, dan angka halaman.
/// Pudar di atas / bawah daftar (efek "awan") merapikan tampilan saat daftar digulir.
class HistoryBrowseView extends StatelessWidget {
  const HistoryBrowseView({
    super.key,
    required this.lc,
    required this.title,
    required this.searchHint,
    required this.controller,
    required this.state,
    required this.savedIds,
    required this.onBack,
    required this.onSearch,
    required this.onCategory,
    required this.onPage,
    required this.onSave,
    required this.onOpen,
    required this.onRefresh,
    this.trailing,
    this.dark = false,
    this.emptyTitle,
    this.emptySub = '',
    this.emptyButtonLabel,
    this.onEmptyButton,
  });

  final AppLocalizer lc;
  final String title;
  final String searchHint;
  final TextEditingController controller;
  final BrowseState state;
  final Set<String> savedIds;
  final VoidCallback onBack;
  final ValueChanged<String> onSearch;
  final ValueChanged<HistoryCategory?> onCategory;
  final ValueChanged<int> onPage;
  final ValueChanged<HistoryItem> onSave;
  final ValueChanged<HistoryItem> onOpen;

  /// Tarik ke bawah di daftar: memuat ulang dari server. Daftar tertahan di bawah animasi memuat dan baris
  /// diganti kerangka berkilau selama prosesnya (lama minimal diatur ViewModel).
  final Future<void> Function() onRefresh;

  /// Tombol di kanan pencarian (Koleksi Tersimpan); null = pencarian selebar layar.
  final Widget? trailing;

  /// true = latar HITAM (halaman Koleksi) supaya beda dari Lihat Sejarah.
  final bool dark;

  /// Pesan saat benar-benar belum ada benda (judul, keterangan, dan tombol opsional). Null = teks bawaan.
  final String? emptyTitle;
  final String emptySub;
  final String? emptyButtonLabel;
  final VoidCallback? onEmptyButton;

  Color get _bg => dark ? Colors.black : kHistoryBg;

  /// Pudar ("awan") di atas dan di bawah daftar: baris yang terpotong tampak memudar, tidak terpotong kasar.
  Widget _fade({required bool top}) => Positioned(
        left: 0,
        right: 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        height: top ? 40 : 64,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                end: top ? Alignment.bottomCenter : Alignment.topCenter,
                colors: [_bg.withValues(alpha: 0.96), _bg.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );

  /// Penunjuk memuat di atas daftar: muncul pelan saat ditarik, lalu berputar selama daftar tertahan.
  Widget _refreshIndicator(BuildContext context, RefreshIndicatorMode mode, double pulled, double trigger, double extent) {
    final spinning = mode == RefreshIndicatorMode.refresh || mode == RefreshIndicatorMode.armed;
    final progress = (pulled / trigger).clamp(0.0, 1.0);
    return Center(
      child: Opacity(
        opacity: spinning ? 1 : progress,
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.6, color: dark ? Colors.white : Colors.black87, value: spinning ? null : progress),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final total = state.totalPages;
    final items = state.pageItems;

    final scaffold = Scaffold(
      backgroundColor: _bg,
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
                        onTap: onBack,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: dark ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                    Text(title, style: AppTextStyles.dash(size: 24, weight: FontWeight.w800, color: dark ? Colors.white : Colors.black)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                children: [
                  Expanded(
                    child: HistorySearchField(
                      controller: controller,
                      hint: searchHint,
                      showClear: state.query.isNotEmpty,
                      dark: dark,
                      onChanged: onSearch,
                      onClear: () {
                        controller.clear();
                        onSearch('');
                      },
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 14), trailing!],
                ],
              ),
            ),
            const SizedBox(height: 22),
            HistoryCategoryChips(lc: lc, selected: state.category, onSelected: onCategory, dark: dark),
            const SizedBox(height: 8),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    // CustomScrollView + kontrol tarik ala iOS: baris turun ke bawah penunjuk memuat dan
                    // tertahan di sana sampai proses selesai (tidak menutupi baris).
                    child: CustomScrollView(
                      // key berubah saat filter / halaman berubah -> daftar mulai dari atas lagi
                      key: ValueKey('${state.query}|${state.category?.name}|${state.currentPage}'),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        CupertinoSliverRefreshControl(
                          onRefresh: onRefresh,
                          refreshTriggerPullDistance: 90,
                          refreshIndicatorExtent: 62,
                          builder: _refreshIndicator,
                        ),
                        if (state.isLoading || state.isRefreshing)
                          SliverToBoxAdapter(child: HistorySkeletonList(dark: dark))
                        else if (items.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            // Pesan statis (tanpa animasi) setelah animasi berkilau selesai.
                            // "Gagal terhubung" hanya bila pemuatan dari server benar-benar gagal (state.loadFailed).
                            child: state.source.isEmpty
                                ? (state.loadFailed
                                    ? StateMessage(title: rv2(lc, 'rv2_conn_title'), subtitle: rv2(lc, 'rv2_conn_sub'), dark: dark)
                                    : StateMessage(
                                        title: emptyTitle ?? lc.t('hist_empty_all'),
                                        subtitle: emptySub,
                                        buttonLabel: emptyButtonLabel,
                                        onButton: onEmptyButton,
                                        dark: dark,
                                      ))
                                : HistoryEmptyState(message: lc.t('hist_no_match'), noMatch: true, dark: dark),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(30, 6, 30, 40),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (_, i) {
                                  final item = items[i];
                                  return HistoryRow(
                                    dark: dark,
                                    item: item,
                                    saved: savedIds.contains(item.id),
                                    lc: lc,
                                    onSave: () => onSave(item),
                                    onOpen: () => onOpen(item),
                                  );
                                },
                                childCount: items.length,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _fade(top: true),
                  _fade(top: false),
                ],
              ),
            ),
            if (!keyboardOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(30, 4, 30, 26),
                child: PagerBar(page: state.currentPage, total: total, onPage: onPage, emptyLabel: '1', dark: dark),
              ),
          ],
        ),
      ),
    );
    // Latar hitam: ikon status bar dibuat terang supaya terlihat.
    return dark ? AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: scaffold) : scaffold;
  }
}
