import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order_section.dart';

/// ATURAN BISNIS pengelompokan Riwayat Tiket:
///   dibuat hari ini            -> "Hari ini"      (weeksAgo 0)
///   1 - 7 hari yang lalu       -> "1 Minggu lalu" (weeksAgo 1)
///   8 - 14 hari yang lalu      -> "2 Minggu lalu" (weeksAgo 2), dan seterusnya.
/// Urutan pesanan di dalam kelompok mengikuti urutan masukan.
class GroupOrdersByWeek {
  const GroupOrdersByWeek();

  List<OrderSection> call(Iterable<Order> orders, {required DateTime now}) {
    final buckets = <int, List<Order>>{};
    for (final o in orders) {
      final days = o.daysAgo(now);
      final weeks = days == 0 ? 0 : (days + 6) ~/ 7;
      buckets.putIfAbsent(weeks, () => <Order>[]).add(o);
    }
    final keys = buckets.keys.toList()..sort();
    return [for (final k in keys) OrderSection(weeksAgo: k, orders: buckets[k]!)];
  }
}
