import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// Pesanan yang dibuat pada satu hari kalender.
class OrderDay {
  const OrderDay({required this.day, required this.orders});
  final DateTime day; // hanya tanggalnya
  final List<Order> orders;
}

/// Mengelompokkan pesanan per hari kalender, terbaru di atas (hari dan pesanan di dalamnya).
List<OrderDay> groupOrdersByDay(List<Order> orders) {
  final sorted = [...orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final days = <OrderDay>[];
  for (final o in sorted) {
    final day = DateTime(o.createdAt.year, o.createdAt.month, o.createdAt.day);
    if (days.isNotEmpty && days.last.day == day) {
      days.last.orders.add(o);
    } else {
      days.add(OrderDay(day: day, orders: [o]));
    }
  }
  return days;
}
