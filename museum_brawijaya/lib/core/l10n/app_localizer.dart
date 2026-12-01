import 'package:museum_brawijaya/core/l10n/app_lang.dart';
import 'package:museum_brawijaya/core/l10n/app_strings.dart';

export 'package:museum_brawijaya/core/l10n/app_lang.dart';

/// Penerjemah teks untuk SATU bahasa. Nilainya tidak berubah (immutable);
/// bahasa aktif disimpan oleh `languageProvider` (lihat language_provider.dart).
///
/// Gaya teks (font, ukuran) ada di `core/theme/app_text_styles.dart`.
class AppLocalizer {
  const AppLocalizer(this.lang);

  final AppLang lang;

  static String nameOf(AppLang l) => const {
        AppLang.en: 'English',
        AppLang.id: 'Indonesia',
      }[l]!;

  /// Terjemahan sesuai bahasa ini.
  String t(String key) => tl(lang, key);

  /// Terjemahan untuk bahasa tertentu (dipakai preview di pop up).
  String tl(AppLang l, String key) => kAppStrings[l]![key] ?? key;

  @override
  bool operator ==(Object other) => other is AppLocalizer && other.lang == lang;

  @override
  int get hashCode => lang.hashCode;
}
