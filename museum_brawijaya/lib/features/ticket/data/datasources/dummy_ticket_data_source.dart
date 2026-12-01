import 'dart:math';

import 'package:museum_brawijaya/features/ticket/data/datasources/ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/models/order_dto.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';

/// Data sementara (disimpan di memori, hilang saat aplikasi dimuat ulang).
/// Kode akses & ID transaksi dibuat acak di sini; nanti dibuat oleh server.
class DummyTicketDataSource implements TicketDataSource {
  final Map<String, OrderDto> _pending = {}; // belum dibayar, kunci = transactionId
  final List<OrderDto> _paid = [];

  @override
  Future<OrderDto> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required String pay,
  }) async {
    final dto = OrderDto(
      userId: userId,
      typeKey: typeKey,
      count: count,
      pay: pay,
      total: TicketPricing.totalFor(typeKey, count),
      name: customerName,
      createdAt: DateTime.now().toIso8601String(),
      accessCode: _randomCode(10),
      transactionId: _randomDigits(18),
    );
    _pending[dto.transactionId] = dto;
    return dto;
  }

  @override
  Future<void> confirmPayment(String transactionId) async {
    final order = _pending.remove(transactionId);
    if (order != null) _paid.add(order); // tiket tercatat -> kode akses bisa dipakai
  }

  @override
  Future<List<OrderDto>> getPaidOrders(String userId) async =>
      _paid.where((o) => o.userId == userId).toList(growable: false);

  @override
  Future<List<OrderDto>> getOrderHistory(String userId) async => [
        for (final o in _pending.values.where((o) => o.userId == userId))
          OrderDto(
            userId: o.userId,
            typeKey: o.typeKey,
            count: o.count,
            pay: o.pay,
            total: o.total,
            name: o.name,
            createdAt: o.createdAt,
            accessCode: o.accessCode,
            transactionId: o.transactionId,
            status: 'pending',
          ),
        ..._paid.where((o) => o.userId == userId),
      ];

  static String _randomCode(int len) {
    final r = Random.secure();
    const up = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lo = 'abcdefghijkmnopqrstuvwxyz';
    const dg = '23456789';
    const all = up + lo + dg;
    final c = <String>[up[r.nextInt(up.length)], lo[r.nextInt(lo.length)], dg[r.nextInt(dg.length)]];
    while (c.length < len) {
      c.add(all[r.nextInt(all.length)]);
    }
    c.shuffle(r);
    return c.join();
  }

  static String _randomDigits(int len) {
    final r = Random.secure();
    return String.fromCharCodes([
      for (int i = 0; i < len; i++) 48 + (i == 0 ? 1 + r.nextInt(9) : r.nextInt(10)),
    ]);
  }
}
