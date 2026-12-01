import 'package:museum_brawijaya/core/l10n/app_lang.dart';

/// 100000 -> "100.000"
String formatNumber(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

const _daysId = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _daysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _monthsIdShort = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const _monthsEnShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _monthsId = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const _monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/// "9 Sep 2026, Rabu"
String formatShortDate(DateTime d, AppLang l) {
  final id = l == AppLang.id;
  return '${d.day} ${(id ? _monthsIdShort : _monthsEnShort)[d.month - 1]} ${d.year}, ${(id ? _daysId : _daysEn)[d.weekday - 1]}';
}

/// "9 September 2026"
String formatLongDate(DateTime d, AppLang l) =>
    '${d.day} ${(l == AppLang.id ? _monthsId : _monthsEn)[d.month - 1]} ${d.year}';

/// Nama hari lengkap: "Senin" / "Monday".
String weekdayName(DateTime d, AppLang l) => (l == AppLang.id ? _daysId : _daysEn)[d.weekday - 1];

/// Tanggal ringkas untuk kotak filter: "Sen, 4 Nov 2026".
String formatChipDate(DateTime d, AppLang l) {
  final id = l == AppLang.id;
  final day = (id ? _daysId : _daysEn)[d.weekday - 1].substring(0, 3);
  return '$day, ${d.day} ${(id ? _monthsIdShort : _monthsEnShort)[d.month - 1]} ${d.year}';
}

/// 275 -> "04.35"
String formatCountdown(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}.${(seconds % 60).toString().padLeft(2, '0')}';
