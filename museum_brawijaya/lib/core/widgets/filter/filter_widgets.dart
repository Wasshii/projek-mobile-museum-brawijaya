import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/core/utils/date_utils.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';

const Color kFilterBg = Color(0xFFEEEEEE);
const Color kFilterGreen = Color(0xFFAEC62C); // tombol filter yang sedang dipakai
const Color kFilterGrey = Color(0xFF858585);
const Color kFilterSpinner = Color(0xFFC8DC5A);

/// Teks tombol filter tanggal saat terpasang: "14 Hari Terakhir" atau "4 Nov - 11 Nov".
String dateRangeLabel(DateRangeFilter f, AppLocalizer lc) {
  if (f.presetDays != null) return lc.t('rv_last_n').replaceAll('{n}', '${f.presetDays}');
  return '${formatChipDate(f.from, lc.lang)} - ${formatChipDate(f.to, lc.lang)}';
}

/// Data satu tombol filter (mis. Status / Tanggal / Jenis Tiket).
class FilterPillData {
  const FilterPillData({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active; // true = filternya terpasang -> teks hijau
  final VoidCallback onTap;
}

/// Baris tombol filter. Bila [hasFilter], muncul tombol silang merah di kiri untuk menghapus semua filter.
class FilterPillBar extends StatelessWidget {
  const FilterPillBar({super.key, required this.pills, required this.hasFilter, required this.onClear});
  final List<FilterPillData> pills;
  final bool hasFilter;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Row(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: hasFilter
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClear,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFFFF0000)),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          for (var i = 0; i < pills.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Flexible(child: _Pill(data: pills[i])),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.data});
  final FilterPillData data;

  @override
  Widget build(BuildContext context) {
    final color = data.active ? kFilterGreen : Colors.black;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: data.onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.only(left: 15, right: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(data.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 11, weight: FontWeight.w700, color: color))),
            const SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}

/// Judul satu hari: "Hari Ini", "Kemarin", atau "Sabtu  9 November 2026" (hari tebal, tanggal abu-abu).
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.day, required this.now, required this.lc});
  final DateTime day;
  final DateTime now;
  final AppLocalizer lc;

  @override
  Widget build(BuildContext context) {
    final bold = AppTextStyles.dash(size: 16, weight: FontWeight.w700);
    final String? special = isSameDay(day, now)
        ? lc.t('rv_today')
        : (isSameDay(day, DateTime(now.year, now.month, now.day - 1)) ? lc.t('rv_yesterday') : null);
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 0, 36, 16),
      child: special != null
          ? Text(special, style: bold)
          : Text.rich(
              TextSpan(children: [
                TextSpan(text: weekdayName(day, lc.lang), style: bold),
                const TextSpan(text: '  '),
                TextSpan(text: formatLongDate(day, lc.lang), style: AppTextStyles.dash(size: 16, weight: FontWeight.w500, color: kFilterGrey)),
              ]),
            ),
    );
  }
}

/// Kerangka pil abu-abu dengan pita gelap yang bergerak ("glossy"), tampil selama daftar dimuat.
class GlossyPillSkeletonList extends StatefulWidget {
  const GlossyPillSkeletonList({super.key, this.rows = 7});
  final int rows;

  @override
  State<GlossyPillSkeletonList> createState() => _GlossyPillSkeletonListState();
}

class _GlossyPillSkeletonListState extends State<GlossyPillSkeletonList> with SingleTickerProviderStateMixin {
  static const Color _base = Color(0xFFD6D6D6);
  static const Color _band = Color(0xFF9E9E9E);

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = _c.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-1.8 + 3.6 * t, -0.6),
            end: Alignment(-0.6 + 3.6 * t, 0.6),
            colors: const [_base, _band, _base],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(rect),
          child: child,
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(36, 16, 36, 0),
        child: Column(
          children: [
            for (var i = 0; i < widget.rows; i++)
              Container(
                height: 63,
                margin: const EdgeInsets.only(bottom: 36),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Daftar yang bisa ditarik ke bawah untuk memuat ulang (daftar tertahan di bawah penunjuk memuat sampai
/// [onRefresh] selesai), tanpa penunjuk gulir, dengan pudar ("awan") di atas dan di bawah.
class RefreshableFadeList extends StatelessWidget {
  const RefreshableFadeList({super.key, required this.onRefresh, required this.slivers});
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;

  Widget _fade({required bool top}) => Positioned(
        left: 0,
        right: 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        height: top ? 36 : 64,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                end: top ? Alignment.bottomCenter : Alignment.topCenter,
                colors: [kFilterBg.withValues(alpha: 0.96), kFilterBg.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      );

  Widget _spinner(BuildContext context, RefreshIndicatorMode mode, double pulled, double trigger, double extent) {
    final spinning = mode == RefreshIndicatorMode.refresh || mode == RefreshIndicatorMode.armed;
    final progress = (pulled / trigger).clamp(0.0, 1.0);
    return Center(
      child: Opacity(
        opacity: spinning ? 1 : progress,
        child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6, color: kFilterSpinner, value: spinning ? null : progress)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: onRefresh, refreshTriggerPullDistance: 90, refreshIndicatorExtent: 62, builder: _spinner),
              ...slivers,
            ],
          ),
        ),
        _fade(top: true),
        _fade(top: false),
      ],
    );
  }
}
