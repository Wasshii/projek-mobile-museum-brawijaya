import 'package:museum_brawijaya/core/network/api_client.dart';

/// Menanyakan ke server apakah sebuah pesanan sudah dibayar
/// (dipakai halaman pembayaran Tunai yang menunggu konfirmasi admin).
abstract class OrderStatusDataSource {
  Future<bool> isPaid(String transactionId);

  /// Pengguna membatalkan pesanan: status di server menjadi "Dibatalkan".
  Future<void> cancel(String transactionId);
}

class RemoteOrderStatusDataSource implements OrderStatusDataSource {
  RemoteOrderStatusDataSource(this._api);
  final ApiClient _api;

  @override
  Future<bool> isPaid(String transactionId) async {
    final res = await _api.get('/api/mobile/orders/$transactionId');
    return (res['order'] as Map<String, dynamic>)['status'] == 'paid';
  }

  @override
  Future<void> cancel(String transactionId) async {
    await _api.post('/api/mobile/orders/$transactionId/cancel');
  }
}

/// Mode dummy: dianggap langsung lunas.
class DummyOrderStatusDataSource implements OrderStatusDataSource {
  @override
  Future<bool> isPaid(String transactionId) async => true;

  @override
  Future<void> cancel(String transactionId) async {}
}
