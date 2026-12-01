import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// KONTRAK data tiket. Implementasi sekarang: `DummyTicketRepository`.
/// Nanti: `ApiTicketRepository` yang memanggil web.
abstract class TicketRepository {
  /// Membuat pesanan baru (status belum dibayar).
  /// Total, kode akses, dan ID transaksi ditentukan oleh repository / server.
  Future<Order> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required PayType pay,
  });

  /// Menandai pesanan sudah DIBAYAR. Sejak ini kode akses miliknya berlaku.
  Future<void> confirmPayment(Order order);

  /// Pesanan yang sudah dibayar milik [userId].
  Future<List<Order>> getPaidOrders(String userId);

  /// Seluruh riwayat pesanan [userId]: pending (belum dibayar), lunas, dan dibatalkan.
  Future<List<Order>> getOrderHistory(String userId);
}
