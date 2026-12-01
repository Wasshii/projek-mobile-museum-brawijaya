/// Rentang tanggal untuk filter daftar (Riwayat Ulasan, Histori Tiket). Hanya tanggalnya yang dihitung;
/// kedua ujung ikut dihitung.
class DateRangeFilter {
  const DateRangeFilter({required this.from, required this.to, this.presetDays});

  final DateTime from;
  final DateTime to;

  /// 7 / 14 / 30 bila rentang ini dari pilihan cepat "N Hari Terakhir"; null bila diatur manual.
  final int? presetDays;

  /// "N hari terakhir": dari N hari sebelum hari ini sampai hari ini.
  factory DateRangeFilter.lastDays(int days, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return DateRangeFilter(from: DateTime(today.year, today.month, today.day - days), to: today, presetDays: days);
  }

  bool contains(DateTime moment) {
    final day = DateTime(moment.year, moment.month, moment.day);
    return !day.isBefore(from) && !day.isAfter(to);
  }
}
