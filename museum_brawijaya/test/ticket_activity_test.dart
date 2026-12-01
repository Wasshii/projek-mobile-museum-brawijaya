// Titik merah aktivitas tiket + riwayat berisi pesanan pending.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/dummy_ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/booking_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [
    sessionStoreProvider.overrideWithValue(MemorySessionStore()),
    ticketDataSourceProvider.overrideWithValue(DummyTicketDataSource()),
  ]);
  addTearDown(c.dispose);
  c.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u1', name: 'Budi Santoso', email: 'budi@gmail.com'));
  c.listen(ticketActivityProvider, (_, __) {}); // jaga provider tetap hidup
  c.listen(bookingViewModelProvider, (_, __) {});
  return c;
}

void main() {
  test('tanpa aktivitas -> tidak ada titik merah', () async {
    final c = _container();
    await _settle();
    expect(c.read(ticketActivityProvider).showDot, isFalse);
  });

  test('beli tiket -> titik merah; dilihat di Riwayat tetap ada selama belum dibayar; lunas -> hilang', () async {
    final c = _container();
    final booking = c.read(bookingViewModelProvider.notifier);
    booking.setCountText('2');
    booking.selectPayment(PayType.cash);
    final order = await booking.createOrder();
    await _settle();

    final activity = c.read(ticketActivityProvider.notifier);
    expect(c.read(ticketActivityProvider).unseen, isTrue); // aktivitas baru
    expect(c.read(ticketActivityProvider).hasPending, isTrue); // belum dibayar
    expect(c.read(ticketActivityProvider).showDot, isTrue);

    activity.markSeen(); // Riwayat Tiket dibuka
    expect(c.read(ticketActivityProvider).showDot, isTrue); // masih belum dibayar

    await c.read(ticketRepositoryProvider).confirmPayment(order); // dibayar
    await activity.refresh();
    expect(c.read(ticketActivityProvider).hasPending, isFalse);
    expect(c.read(ticketActivityProvider).showDot, isFalse);
  });

  test('riwayat memuat pesanan pending dengan status pending', () async {
    final c = _container();
    final booking = c.read(bookingViewModelProvider.notifier);
    booking.setCountText('1');
    booking.selectPayment(PayType.qr);
    await booking.createOrder();

    final history = await c.read(ticketRepositoryProvider).getOrderHistory('u1');
    expect(history.single.status, OrderStatus.pending);
  });

  test('titik merah dipisah per akun', () async {
    final c = _container();
    final booking = c.read(bookingViewModelProvider.notifier);
    booking.setCountText('1');
    booking.selectPayment(PayType.qr);
    await booking.createOrder();
    await _settle();
    expect(c.read(ticketActivityProvider).showDot, isTrue);

    c.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u2', name: 'Sese Gege', email: 'sese@gmail.com'));
    await _settle();
    expect(c.read(ticketActivityProvider).showDot, isFalse); // akun lain bersih
  });
}
