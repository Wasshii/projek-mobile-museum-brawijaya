import 'package:museum_brawijaya/features/ticket/data/datasources/ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/repositories/ticket_repository.dart';

/// Implementasi [TicketRepository]: memanggil [TicketDataSource] dan memetakan DTO <-> entity.
class TicketRepositoryImpl implements TicketRepository {
  TicketRepositoryImpl(this._dataSource);
  final TicketDataSource _dataSource;

  @override
  Future<Order> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required PayType pay,
  }) async {
    final dto = await _dataSource.createOrder(
      userId: userId,
      customerName: customerName,
      typeKey: typeKey,
      count: count,
      pay: pay.name,
    );
    return dto.toEntity();
  }

  @override
  Future<void> confirmPayment(Order order) => _dataSource.confirmPayment(order.transactionId);

  @override
  Future<List<Order>> getPaidOrders(String userId) async {
    final dtos = await _dataSource.getPaidOrders(userId);
    return dtos.map((d) => d.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Order>> getOrderHistory(String userId) async {
    final dtos = await _dataSource.getOrderHistory(userId);
    return dtos.map((d) => d.toEntity()).toList(growable: false);
  }
}
