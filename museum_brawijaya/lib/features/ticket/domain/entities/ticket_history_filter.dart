import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// Rentang waktu pada tombol "Hari Ini / 1 Minggu Lalu / 1 Bulan Lalu".
/// Rentang bersifat kumulatif: "1 Bulan Lalu" mencakup juga minggu-minggu sebelumnya.
enum TicketHistoryRange {
  today(0),
  week(7),
  month(30);

  const TicketHistoryRange(this.maxDaysAgo);

  /// Pesanan yang lebih lama dari ini (dalam hari) tidak ditampilkan.
  final int maxDaysAgo;
}

/// Filter jenis tiket pada tombol filter.
enum TicketTypeFilter { all, selfGuided, guided }

/// Semua pilihan filter Riwayat Tiket.
class TicketHistoryFilter {
  const TicketHistoryFilter({this.range = TicketHistoryRange.today, this.type = TicketTypeFilter.all, this.pay});

  final TicketHistoryRange range;
  final TicketTypeFilter type;

  /// null = semua cara pembayaran.
  final PayType? pay;

  TicketHistoryFilter copyWith({TicketHistoryRange? range, TicketTypeFilter? type, PayType? pay, bool clearPay = false}) =>
      TicketHistoryFilter(
        range: range ?? this.range,
        type: type ?? this.type,
        pay: clearPay ? null : (pay ?? this.pay),
      );
}
