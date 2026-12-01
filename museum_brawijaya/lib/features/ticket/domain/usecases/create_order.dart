import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/repositories/ticket_repository.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';

/// ATURAN BISNIS pemesanan tiket (mandiri / pemandu): jumlah minimal 1 dan cara bayar wajib dipilih.
/// Melempar [ArgumentError] jika aturan dilanggar (layar sudah mencegahnya lebih dulu).
class CreateOrder {
  CreateOrder(this._repository);
  final TicketRepository _repository;

  Future<Order> call({
    required String userId,
    required String customerName,
    required int count,
    required PayType? pay,
    String typeKey = kSelfGuidedTypeKey, // atau kGuideTypeKey
  }) async {
    if (count < 1) throw ArgumentError.value(count, 'count', 'Jumlah tiket minimal 1');
    if (pay == null) throw ArgumentError.notNull('pay');
    return _repository.createOrder(
      userId: userId,
      customerName: customerName,
      typeKey: typeKey,
      count: count,
      pay: pay,
    );
  }
}
