import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// Satu kelompok pesanan di daftar Riwayat Tiket.
class OrderSection {
  const OrderSection({required this.weeksAgo, required this.orders});

  /// 0 = "Hari ini", 1 = "1 Minggu lalu", 2 = "2 Minggu lalu", dst.
  final int weeksAgo;
  final List<Order> orders;
}
