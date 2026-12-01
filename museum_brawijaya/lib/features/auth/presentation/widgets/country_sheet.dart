import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';

/// Pop up pilih negara. Mengembalikan negara terpilih setelah tombol Konfirmasi ditekan.
Future<Country?> showCountrySheet(BuildContext context, Country current) {
  return showModalBottomSheet<Country>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _CountrySheet(initial: current),
  );
}

class _CountrySheet extends ConsumerStatefulWidget {
  const _CountrySheet({required this.initial});
  final Country initial;
  @override
  ConsumerState<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends ConsumerState<_CountrySheet> {
  late Country _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: const Color(0xFFD9D9D9), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Text(lc.t('country_sheet_title'), style: AppTextStyles.title().copyWith(fontSize: 22)),
            const SizedBox(height: 20),
            for (final c in kCountries) _tile(lc, c),
            const SizedBox(height: 16),
            BlackButton(
              label: lc.t('confirm'),
              icon: Icons.check_rounded,
              textStyle: AppTextStyles.body(),
              onTap: () => Navigator.of(context).pop(_selected),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(AppLocalizer lc, Country c) {
    final sel = c.iso == _selected.iso;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() => _selected = c),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: sel ? const Color(0xFFF5F5F5) : Colors.white,
            border: Border.all(color: sel ? Colors.black : const Color(0xFFE0E0E0), width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(lc.t(c.nameKey), style: AppTextStyles.body(size: 16, color: Colors.black, weight: FontWeight.w600)),
              ),
              Text(c.dial, style: AppTextStyles.body(size: 15, color: const Color(0xFF777777))),
              const SizedBox(width: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  sel ? Icons.check_circle_rounded : Icons.circle_outlined,
                  key: ValueKey(sel),
                  color: sel ? Colors.black : const Color(0xFFBDBDBD),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
