// Multi-akun di satu HP: SessionBook (murni) + AuthViewModel (ganti akun, Log Out).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/presence/data/datasources/dummy_presence_data_source.dart';

const _a = AppUser(id: '1', name: 'Fernanda Ichiro', email: 'a@gmail.com');
const _b = AppUser(id: '2', name: 'Sese Gege', phone: '+62812345678');

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [
    sessionStoreProvider.overrideWithValue(MemorySessionStore()),
    presenceDataSourceProvider.overrideWithValue(DummyPresenceDataSource()),
  ]);
  addTearDown(c.dispose);
  return c;
}

/// Meniru login: data source mengisi token di klien jaringan, lalu setUser dipanggil.
void _login(ProviderContainer c, AppUser u, String token) {
  c.read(apiClientProvider).authToken = token;
  c.read(authViewModelProvider.notifier).setUser(u);
}

void main() {
  group('SessionBook', () {
    test('withAccount menambah, mengaktifkan, dan memperbarui tanpa duplikat', () {
      var book = const SessionBook().withAccount(const StoredSession(token: 't1', user: _a));
      book = book.withAccount(const StoredSession(token: 't2', user: _b));
      expect(book.accounts.length, 2);
      expect(book.activeId, '2');
      expect(book.onboarded, isTrue);

      book = book.withAccount(const StoredSession(token: 't1-baru', user: _a));
      expect(book.accounts.length, 2);
      expect(book.active?.token, 't1-baru');
    });

    test('without membuang akun aktif tetapi akun lain tetap ada', () {
      var book = const SessionBook()
          .withAccount(const StoredSession(token: 't1', user: _a))
          .withAccount(const StoredSession(token: 't2', user: _b));
      book = book.without('2');
      expect(book.active, isNull);
      expect(book.accounts.map((s) => s.user.id), ['1']);
      expect(book.onboarded, isTrue); // sudah pernah masuk -> tidak kembali ke pengantar
    });
  });

  group('AuthViewModel multi-akun', () {
    test('dua akun tersimpan, akun aktif paling atas', () {
      final c = _container();
      _login(c, _a, 't1');
      _login(c, _b, 't2');
      final vm = c.read(authViewModelProvider.notifier);
      expect(vm.accounts.map((u) => u.id), ['2', '1']);
      expect(c.read(authViewModelProvider)?.id, '2');
    });

    test('switchTo memindahkan akun aktif dan token', () async {
      final c = _container();
      _login(c, _a, 't1');
      _login(c, _b, 't2');
      await c.read(authViewModelProvider.notifier).switchTo('1');
      expect(c.read(currentUserNameProvider), 'Fernanda Ichiro');
      expect(c.read(apiClientProvider).authToken, 't1');
    });

    test('logout hanya membuang akun aktif', () {
      final c = _container();
      _login(c, _a, 't1');
      _login(c, _b, 't2');
      final vm = c.read(authViewModelProvider.notifier);
      vm.logout();
      expect(c.read(authViewModelProvider), isNull);
      expect(vm.accounts.map((u) => u.id), ['1']);
      vm.logout(); // dipanggil lagi tidak error
    });
  });
}
