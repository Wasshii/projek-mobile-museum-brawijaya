// Histori Tiket: filter status + tanggal + jenis tiket, pengelompokan per hari, dan ViewModel.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/dummy_ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/filter_orders.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/group_orders_by_day.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_history_view_model.dart';

Order _o(String id, DateTime at, {OrderStatus status = OrderStatus.paid, String type = kSelfGuidedTypeKey}) => Order(
      userId: 'u1',
      typeKey: type,
      count: 2,
      pay: PayType.cash,
      total: 20000,
      name: 'Budi',
      createdAt: at,
      accessCode: 'KODE$id',
      transactionId: id,
      status: status,
    );

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  final now = DateTime(2026, 11, 11, 10);
  final orders = [
    _o('a', DateTime(2026, 11, 11, 9), status: OrderStatus.pending),
    _o('b', DateTime(2026, 11, 11, 8)),
    _o('c', DateTime(2026, 11, 9, 20), status: OrderStatus.cancelled, type: kGuideTypeKey),
    _o('d', DateTime(2026, 10, 20, 12), type: kGuideTypeKey),
  ];

  group('filterOrders', () {
    test('tanpa filter -> semua', () => expect(filterOrders(orders).length, 4));
    test('status', () {
      expect(filterOrders(orders, status: OrderStatus.paid).map((o) => o.transactionId), ['b', 'd']);
      expect(filterOrders(orders, status: OrderStatus.cancelled).map((o) => o.transactionId), ['c']);
      expect(filterOrders(orders, status: OrderStatus.pending).map((o) => o.transactionId), ['a']);
    });
    test('jenis tiket', () {
      expect(filterOrders(orders, typeKey: kGuideTypeKey).map((o) => o.transactionId), ['c', 'd']);
    });
    test('tanggal', () {
      expect(filterOrders(orders, date: DateRangeFilter.lastDays(7, now)).map((o) => o.transactionId), ['a', 'b', 'c']);
    });
    test('ketiganya digabung', () {
      final r = filterOrders(orders, status: OrderStatus.paid, typeKey: kGuideTypeKey, date: DateRangeFilter.lastDays(30, now));
      expect(r.map((o) => o.transactionId), ['d']);
    });
  });

  test('groupOrdersByDay: per hari kalender, terbaru di atas', () {
    final days = groupOrdersByDay(orders.reversed.toList());
    expect(days.length, 3);
    expect(days.first.day, DateTime(2026, 11, 11));
    expect(days.first.orders.map((o) => o.transactionId), ['a', 'b']);
  });

  test('ViewModel: dibuka tanpa filter, pasang / hapus filter', () async {
    final ds = DummyTicketDataSource();
    final c = ProviderContainer(overrides: [
      sessionStoreProvider.overrideWithValue(MemorySessionStore()),
      ticketDataSourceProvider.overrideWithValue(ds),
      ticketHistoryLoadingTimeProvider.overrideWithValue(Duration.zero),
    ]);
    addTearDown(c.dispose);
    c.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u1', name: 'Budi', email: 'budi@gmail.com'));

    final repo = c.read(ticketRepositoryProvider);
    final paid = await repo.createOrder(userId: 'u1', customerName: 'Budi', typeKey: kSelfGuidedTypeKey, count: 1, pay: PayType.cash);
    await repo.confirmPayment(paid);
    await repo.createOrder(userId: 'u1', customerName: 'Budi', typeKey: kGuideTypeKey, count: 1, pay: PayType.qr); // tetap pending

    c.listen(ticketHistoryViewModelProvider, (_, __) {});
    TicketHistoryState s() => c.read(ticketHistoryViewModelProvider);
    final vm = c.read(ticketHistoryViewModelProvider.notifier);

    expect(s().isBusy, isTrue);
    await _settle();
    expect(s().isBusy, isFalse);
    expect(s().hasFilter, isFalse);
    expect(s().filtered.length, 2);

    await vm.applyStatus(OrderStatus.paid);
    expect(s().filtered.single.typeKey, kSelfGuidedTypeKey);

    await vm.applyType(kGuideTypeKey); // paid + guide -> kosong
    expect(s().filtered, isEmpty);
    expect(s().hasFilter, isTrue);

    await vm.clearFilters();
    expect(s().hasFilter, isFalse);
    expect(s().filtered.length, 2);
  });
}
