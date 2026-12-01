import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/models/order_dto.dart';

/// Pesanan tiket lewat backend (`/api/mobile/orders`). Total, kode akses, dan ID transaksi
/// ditentukan SERVER; pesanan tampil di menu Keuangan > Uang Masuk (web admin).
class RemoteTicketDataSource implements TicketDataSource {
  RemoteTicketDataSource(this._api);
  final ApiClient _api;

  @override
  Future<OrderDto> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required String pay,
  }) async {
    // userId & customerName diambil server dari token akun, bukan dari aplikasi.
    final res = await _api.post('/api/mobile/orders', body: {'type_key': typeKey, 'count': count, 'pay': pay});
    return OrderDto.fromJson(res['order'] as Map<String, dynamic>);
  }

  /// Hanya QRIS (simulasi bayar). Tunai dikonfirmasi admin di web.
  @override
  Future<void> confirmPayment(String transactionId) async {
    await _api.post('/api/mobile/orders/$transactionId/pay');
  }

  @override
  Future<List<OrderDto>> getPaidOrders(String userId) async {
    final res = await _api.get('/api/mobile/orders');
    return (res['orders'] as List<dynamic>)
        .map((e) => OrderDto.fromJson(e as Map<String, dynamic>))
        .where((o) => o.status == 'paid')
        .toList(growable: false);
  }

  /// Riwayat Tiket: pending (belum dibayar), lunas, dan dibatalkan. Pesanan pending tetap tercatat
  /// di server sampai dibayar / dibatalkan, jadi pengguna bisa melanjutkannya dari Riwayat Tiket.
  @override
  Future<List<OrderDto>> getOrderHistory(String userId) async {
    final res = await _api.get('/api/mobile/orders');
    return (res['orders'] as List<dynamic>)
        .map((e) => OrderDto.fromJson(e as Map<String, dynamic>))
        .where((o) => o.status == 'pending' || o.status == 'paid' || o.status == 'cancelled')
        .toList(growable: false);
  }
}
