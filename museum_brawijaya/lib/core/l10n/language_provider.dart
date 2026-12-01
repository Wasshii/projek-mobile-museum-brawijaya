import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';

/// Bahasa aktif. Semua halaman "mendengarkan" provider ini
/// (`ref.watch(languageProvider)`), jadi saat bahasa diganti semua teks ikut berubah.
class LanguageViewModel extends Notifier<AppLocalizer> {
  @override
  AppLocalizer build() => const AppLocalizer(AppLang.id); // bahasa awal (sesuai desain: "Indonesia")

  void setLang(AppLang value) {
    if (value == state.lang) return;
    state = AppLocalizer(value);
  }
}

final languageProvider = NotifierProvider<LanguageViewModel, AppLocalizer>(LanguageViewModel.new);
