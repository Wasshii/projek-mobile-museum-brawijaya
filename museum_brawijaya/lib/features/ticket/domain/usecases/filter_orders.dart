import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// ATURAN BISNIS filter Histori Tiket: status, rentang tanggal, dan jenis tiket digabung (semuanya harus cocok).
/// Filter yang null = tidak dipakai. [typeKey] = kSelfGuidedTypeKey / kGuideTypeKey.
List<Order> filterOrders(List<Order> orders, {OrderStatus? status, DateRangeFilter? date, String? typeKey}) {
  return orders.where((o) {
    if (status != null && o.status != status) return false;
    if (typeKey != null && o.typeKey != typeKey) return false;
    if (date != null && !date.contains(o.createdAt)) return false;
    return true;
  }).toList(growable: false);
}
