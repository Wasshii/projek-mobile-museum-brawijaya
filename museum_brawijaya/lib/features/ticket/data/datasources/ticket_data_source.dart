import 'package:museum_brawijaya/features/ticket/data/models/order_dto.dart';

/// Sumber data tiket. Sekarang: [DummyTicketDataSource]. Nanti: `RemoteTicketDataSource`.
abstract class TicketDataSource {
  /// [pay] = "cash" | "qr". Total, kode akses, dan ID transaksi ditentukan sumber data (server).
  Future<OrderDto> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required String pay,
  });

  /// Menandai pesanan [transactionId] sudah DIBAYAR.
  Future<void> confirmPayment(String transactionId);

  /// Pesanan yang SUDAH DIBAYAR milik [userId] (dasar kode akses).
  Future<List<OrderDto>> getPaidOrders(String userId);

  /// Seluruh riwayat pesanan [userId]: belum dibayar (pending), lunas, dan dibatalkan.
  Future<List<OrderDto>> getOrderHistory(String userId);
}
