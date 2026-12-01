// Kode akses tersimpan di HP: tidak diminta lagi sampai kedaluwarsa, dan pemberitahuan saat habis.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/access/data/datasources/access_grant_store.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

/// [store] dipakai bersama dua container = meniru HP yang sama sebelum / sesudah aplikasi dimulai ulang.
ProviderContainer _app(AccessGrantStore store) {
  final c = ProviderContainer(overrides: [
    sessionStoreProvider.overrideWithValue(MemorySessionStore()),
    accessGrantStoreProvider.overrideWithValue(store),
  ]);
  addTearDown(c.dispose);
  c.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u1', name: 'Budi Santoso', email: 'budi@gmail.com'));
  c.listen(accessViewModelProvider, (_, __) {});
  return c;
}

Future<String> _buyAndPay(ProviderContainer c) async {
  final repo = c.read(ticketRepositoryProvider);
  final order = await repo.createOrder(userId: 'u1', customerName: 'Budi', typeKey: 'booking_title', count: 1, pay: PayType.cash);
  await repo.confirmPayment(order);
  return order.accessCode;
}

void main() {
  test('setelah aplikasi dimulai ulang, akun yang sudah memasukkan kode tetap terbuka', () async {
    final store = MemoryAccessGrantStore();

    final first = _app(store);
    final code = await _buyAndPay(first);
    expect(await first.read(accessViewModelProvider.notifier).submitCode(code), isTrue);
    expect(first.read(accessViewModelProvider.notifier).isUnlocked, isTrue);
    await _settle();

    // "Server / HP dimatikan lalu dihidupkan lagi": container baru, penyimpanan yang sama
    final second = _app(store);
    await _settle();
    expect(second.read(accessViewModelProvider.notifier).isUnlocked, isTrue); // tidak diminta kode lagi
  });

  test('akun lain tidak ikut terbuka', () async {
    final store = MemoryAccessGrantStore();
    final c = _app(store);
    final code = await _buyAndPay(c);
    await c.read(accessViewModelProvider.notifier).submitCode(code);
    await _settle();

    final other = _app(store);
    other.read(authViewModelProvider.notifier).setUser(const AppUser(id: 'u2', name: 'Orang Lain', email: 'lain@gmail.com'));
    await _settle();
    expect(other.read(accessViewModelProvider.notifier).isUnlocked, isFalse);
  });

  test('catatan yang sudah kedaluwarsa dibuang saat aplikasi dimulai (tanpa pop up)', () async {
    final store = MemoryAccessGrantStore();
    await store.save({'u1': DateTime.now().subtract(const Duration(minutes: 1))});

    final c = _app(store);
    await _settle();
    expect(c.read(accessViewModelProvider.notifier).isUnlocked, isFalse);
    expect(c.read(accessViewModelProvider).expiredNotices, 0);
    expect(await store.load(), isEmpty);
  });

  test('akses habis saat aplikasi dipakai -> terkunci + pemberitahuan naik', () async {
    final store = MemoryAccessGrantStore();
    await store.save({'u1': DateTime.now().add(const Duration(milliseconds: 300))});

    final c = _app(store);
    await _settle();
    final vm = c.read(accessViewModelProvider.notifier);
    expect(vm.isUnlocked, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    vm.checkExpiry(); // sama dengan yang dilakukan timer / saat aplikasi aktif lagi
    expect(vm.isUnlocked, isFalse);
    expect(c.read(accessViewModelProvider).expiredNotices, 1);
    expect(await store.load(), isEmpty);
  });

  test('akun dihapus -> catatan aksesnya dibuang', () async {
    final store = MemoryAccessGrantStore();
    final c = _app(store);
    final code = await _buyAndPay(c);
    final vm = c.read(accessViewModelProvider.notifier);
    await vm.submitCode(code);
    await _settle();

    await vm.forget('u1');
    expect(vm.isUnlocked, isFalse);
    expect(await store.load(), isEmpty);
  });
}
