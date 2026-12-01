import 'package:museum_brawijaya/core/utils/date_utils.dart';
import 'package:museum_brawijaya/features/access/data/datasources/access_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/ticket_data_source.dart';

/// Dummy: kode valid = milik tiket yang dibeli akun ini pada HARI INI
/// (dibaca dari pesanan yang sudah dibayar di [TicketDataSource]).
class DummyAccessDataSource implements AccessDataSource {
  DummyAccessDataSource(this._tickets);
  final TicketDataSource _tickets;

  @override
  Future<bool> verifyAccessCode({required String userId, required String code}) async {
    final orders = await _tickets.getPaidOrders(userId);
    final now = DateTime.now();
    return orders.any((o) => o.accessCode == code && isSameDay(DateTime.parse(o.createdAt), now));
  }
}
