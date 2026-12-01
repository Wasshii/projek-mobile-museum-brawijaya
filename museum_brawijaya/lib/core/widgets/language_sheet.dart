import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';

Future<void> showLanguageSheet(BuildContext context, AppLang current) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _LanguageSheet(initial: current),
  );
}

class _LanguageSheet extends ConsumerStatefulWidget {
  const _LanguageSheet({required this.initial});
  final AppLang initial;
  @override
  ConsumerState<_LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends ConsumerState<_LanguageSheet> {
  /// Jeda memuat setelah Konfirmasi sebelum bahasa benar-benar berganti.
  static const Duration _loadingTime = Duration(seconds: 3);

  late AppLang _selected = widget.initial; // pilihan sementara, belum dikonfirmasi
  bool _loading = false;

  /// Konfirmasi: tombol memuat selama 3 detik, lalu bahasa berganti dan sheet turun ke bawah.
  Future<void> _confirm() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future<void>.delayed(_loadingTime);
    if (!mounted) return;
    ref.read(languageProvider.notifier).setLang(_selected); // semua halaman langsung ganti bahasa
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return PopScope(
      canPop: !_loading, // selama memuat, sheet tidak bisa ditutup
      child: SafeArea(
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
            Text(lc.tl(_selected, 'lang_sheet_title'),
                style: AppTextStyles.title().copyWith(fontSize: 22)),
            const SizedBox(height: 20),
            for (final l in AppLang.values) _tile(lc, l),
            const SizedBox(height: 16),
            BlackButton(
              label: lc.tl(_selected, 'confirm'),
              icon: Icons.check_rounded,
              textStyle: AppTextStyles.body(),
              loading: _loading,
              onTap: _confirm,
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _tile(AppLocalizer lc, AppLang l) {
    final sel = l == _selected;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: _loading ? null : () => setState(() => _selected = l),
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
                child: Text(AppLocalizer.nameOf(l),
                    style: AppTextStyles.body(size: 16, color: Colors.black, weight: FontWeight.w600)),
              ),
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
