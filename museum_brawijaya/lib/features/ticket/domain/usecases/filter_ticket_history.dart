import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/ticket_history_filter.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';

/// ATURAN BISNIS Riwayat Tiket: pilih pesanan yang masuk rentang waktu, jenis tiket, dan
/// cara bayar yang dipilih, lalu urutkan dari yang TERBARU.
class FilterTicketHistory {
  const FilterTicketHistory();

  List<Order> call(Iterable<Order> orders, {required DateTime now, required TicketHistoryFilter filter}) {
    final result = orders.where((o) {
      if (o.daysAgo(now) > filter.range.maxDaysAgo) return false;
      final isSelfGuided = o.typeKey == kSelfGuidedTypeKey;
      switch (filter.type) {
        case TicketTypeFilter.all:
          break;
        case TicketTypeFilter.selfGuided:
          if (!isSelfGuided) return false;
        case TicketTypeFilter.guided:
          if (isSelfGuided) return false;
      }
      if (filter.pay != null && o.pay != filter.pay) return false;
      return true;
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }
}
