import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/utils/formatters.dart';
import 'package:museum_brawijaya/core/widgets/blur_sheet.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/filter_reviews.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';

/// Hasil pop up filter. Dibungkus supaya "Pasang Filter tanpa pilihan" ([value] null) bisa dibedakan dari
/// pop up yang ditutup tanpa memasang apa pun (hasilnya null).
class ReviewFilterChoice<T> {
  const ReviewFilterChoice(this.value);
  final T? value;
}

const Color _sheetBg = Color(0xFFEEEEEE);

/// Pop up "Filter Status" (naik dari bawah): Telah Di Balas / Belum Di Balas.
Future<ReviewFilterChoice<ReviewStatus>?> showReviewStatusSheet(
        BuildContext context, ReviewStatus? current) =>
    showBlurSheet<ReviewFilterChoice<ReviewStatus>>(context,
        builder: (_) => _StatusSheet(current: current));

/// Pop up "Filter Tanggal": 7 / 14 / 30 hari terakhir atau rentang Dari - Sampai yang diatur sendiri.
Future<ReviewFilterChoice<DateRangeFilter>?> showReviewDateSheet(
        BuildContext context, DateRangeFilter? current, DateTime now) =>
    showBlurSheet<ReviewFilterChoice<DateRangeFilter>>(context,
        builder: (_) => _DateSheet(current: current, now: now));

// ===================================================================== bagian bersama
class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold(
      {required this.title,
      required this.canClear,
      required this.onClear,
      required this.onApply,
      required this.applyLabel,
      required this.clearLabel,
      required this.child});
  final String title;
  final bool canClear;
  final VoidCallback onClear;
  final VoidCallback onApply;
  final String applyLabel;
  final String clearLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.86;
    return BlurSheet(
      color: _sheetBg,
      handleColor: const Color(0xFFC4C4C4),
      radius: 50,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                      child: Text(title,
                          style: AppTextStyles.dash(
                              size: 26, weight: FontWeight.w700))),
                  _ClearButton(
                      label: clearLabel, enabled: canClear, onTap: onClear),
                ],
              ),
              const SizedBox(height: 26),
              Flexible(
                  child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(), child: child)),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: FeedbackPillButton(label: applyLabel, onTap: onApply),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Hapus": abu-abu saat belum ada pilihan, merah saat ada pilihan yang bisa dihapus.
class _ClearButton extends StatelessWidget {
  const _ClearButton(
      {required this.label, required this.enabled, required this.onTap});
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? kFbRed : const Color(0xFF8A8A8A);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(15)),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 220),
          style: AppTextStyles.dash(
              size: 10, weight: FontWeight.w700, color: color),
          child: Text(label),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 2)),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
                color: Colors.black, shape: BoxShape.circle)),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow(
      {required this.title,
      this.subtitle,
      required this.selected,
      required this.onTap});
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.dash(
                          size: 19, weight: FontWeight.w500)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!,
                        style: AppTextStyles.dash(
                            size: 13, weight: FontWeight.w500, color: kFbGrey)),
                  ],
                ],
              ),
            ),
            _Radio(selected: selected),
          ],
        ),
      ),
    );
  }
}

// ===================================================================== filter status
class _StatusSheet extends ConsumerStatefulWidget {
  const _StatusSheet({required this.current});
  final ReviewStatus? current;

  @override
  ConsumerState<_StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends ConsumerState<_StatusSheet> {
  late ReviewStatus? _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return _SheetScaffold(
      title: lc.t('rv_filter_status'),
      clearLabel: lc.t('rv_clear'),
      applyLabel: lc.t('rv_apply'),
      canClear: _selected != null,
      onClear: () => setState(() => _selected = null),
      onApply: () => Navigator.of(context)
          .pop(ReviewFilterChoice<ReviewStatus>(_selected)),
      child: Column(
        children: [
          _OptionRow(
              title: lc.t('rv_f_replied'),
              selected: _selected == ReviewStatus.replied,
              onTap: () => setState(() => _selected = ReviewStatus.replied)),
          _OptionRow(
              title: lc.t('rv_f_pending'),
              selected: _selected == ReviewStatus.pending,
              onTap: () => setState(() => _selected = ReviewStatus.pending)),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}

// ===================================================================== filter tanggal
class _DateSheet extends ConsumerStatefulWidget {
  const _DateSheet({required this.current, required this.now});
  final DateRangeFilter? current;
  final DateTime now;

  @override
  ConsumerState<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends ConsumerState<_DateSheet> {
  static const List<int> presets = [7, 14, 30];

  late DateRangeFilter? _selected = widget.current; // null = belum ada pilihan

  DateTime get _today =>
      DateTime(widget.now.year, widget.now.month, widget.now.day);

  /// Nilai yang tampil di kotak Dari / Sampai: pilihan saat ini, atau 7 hari terakhir bila belum ada.
  DateRangeFilter get _shown =>
      _selected ?? DateRangeFilter.lastDays(7, widget.now);

  Future<void> _pick({required bool from}) async {
    final shown = _shown;
    final picked = await showDatePicker(
      context: context,
      initialDate: from ? shown.from : shown.to,
      firstDate: DateTime(2020),
      lastDate: _today,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
                primary: Colors.black,
                onPrimary: Colors.white,
                onSurface: Colors.black)),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    final day = DateTime(picked.year, picked.month, picked.day);
    // "Dari" tidak boleh melewati "Sampai" (dan sebaliknya): yang satunya ikut disesuaikan
    var start = from ? day : shown.from;
    var end = from ? shown.to : day;
    if (start.isAfter(end)) {
      if (from) {
        end = start;
      } else {
        start = end;
      }
    }
    setState(() => _selected = DateRangeFilter(from: start, to: end));
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final shown = _shown;
    return _SheetScaffold(
      title: lc.t('rv_filter_date'),
      clearLabel: lc.t('rv_clear'),
      applyLabel: lc.t('rv_apply'),
      canClear: _selected != null,
      onClear: () => setState(() => _selected = null),
      onApply: () => Navigator.of(context)
          .pop(ReviewFilterChoice<DateRangeFilter>(_selected)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < presets.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFD9D9D9)),
            Builder(builder: (_) {
              final f = DateRangeFilter.lastDays(presets[i], widget.now);
              return _OptionRow(
                title: lc.t('rv_last_n').replaceAll('{n}', '${presets[i]}'),
                subtitle:
                    '${formatChipDate(f.from, lc.lang)} - ${formatChipDate(f.to, lc.lang)}',
                selected: _selected?.presetDays == presets[i],
                onTap: () => setState(() => _selected = f),
              );
            }),
          ],
          const SizedBox(height: 22),
          Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(lc.t('rv_set_date'),
                  style:
                      AppTextStyles.dash(size: 19, weight: FontWeight.w500))),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _DateBox(
                      label: lc.t('rv_from'),
                      value: formatChipDate(shown.from, lc.lang),
                      onTap: () => _pick(from: true))),
              const SizedBox(width: 14),
              Expanded(
                  child: _DateBox(
                      label: lc.t('rv_to'),
                      value: formatChipDate(shown.to, lc.lang),
                      onTap: () => _pick(from: false))),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox(
      {required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
        decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD5D5D5)),
            borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppTextStyles.dash(size: 11, weight: FontWeight.w500)),
            const SizedBox(height: 12),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.dash(
                    size: 12, weight: FontWeight.w500, color: kFbGrey)),
          ],
        ),
      ),
    );
  }
}
