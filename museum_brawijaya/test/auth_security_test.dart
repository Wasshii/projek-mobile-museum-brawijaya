// Login email + password (dengan / tanpa Verifikasi Dua Langkah), lupa password, dan saklar Verifikasi Dua Langkah.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/login_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/password_reset_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/forgot_password_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/login_view_model.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/security_view_model.dart';

/// Login tiruan: 2 langkah hidup -> butuh kode; mati -> langsung masuk.
class _FakeLogin implements LoginDataSource {
  _FakeLogin({required this.twoStep});
  final bool twoStep;
  static const _user = AppUserDto(id: 'u1', name: 'Budi', email: 'budi@gmail.com');

  @override
  Future<LoginRequestResult> requestLogin({required bool isPhone, required String contact, required String password}) async =>
      twoStep ? const LoginRequestResult(requiresCode: true) : const LoginRequestResult(requiresCode: false, user: _user);

  @override
  Future<AppUserDto> verifyLogin({required String contact, required String code}) async => _user;
}

ProviderContainer _container({LoginDataSource? login}) {
  final c = ProviderContainer(overrides: [
    sessionStoreProvider.overrideWithValue(MemorySessionStore()),
    passwordResetDataSourceProvider.overrideWithValue(DummyPasswordResetDataSource()),
    if (login != null) loginDataSourceProvider.overrideWithValue(login),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('Login', () {
    test('Verifikasi Dua Langkah MATI: password benar langsung masuk (tanpa kode)', () async {
      final c = _container(login: _FakeLogin(twoStep: false));
      final out = await c.read(loginViewModelProvider.notifier).requestLogin(isPhone: false, contact: 'budi@gmail.com', password: 'Haha771@@@@');
      expect(out.errorKey, isNull);
      expect(out.needsCode, isFalse);
      expect(c.read(authViewModelProvider)?.id, 'u1');
    });

    test('Verifikasi Dua Langkah HIDUP: butuh kode, akun baru masuk setelah kode benar', () async {
      final c = _container(login: _FakeLogin(twoStep: true));
      final vm = c.read(loginViewModelProvider.notifier);
      final out = await vm.requestLogin(isPhone: false, contact: 'budi@gmail.com', password: 'Haha771@@@@');
      expect(out.needsCode, isTrue);
      expect(c.read(authViewModelProvider), isNull); // belum masuk
      expect(await vm.verify(''), isNotNull); // kode kosong ditolak
      expect(await vm.verify('123456'), isNull);
      expect(c.read(authViewModelProvider)?.id, 'u1');
    });
  });

  group('Lupa password', () {
    test('email kosong / salah format / tidak terdaftar', () async {
      final c = _container();
      final vm = c.read(forgotPasswordViewModelProvider.notifier);
      expect(await vm.sendCode('  '), 'login_email_first');
      expect(await vm.sendCode('bukan-email'), 'email_invalid');
      expect(await vm.sendCode(DummyPasswordResetDataSource.unknownEmail), 'forgot_email_not_found');
    });

    test('alur penuh: kode -> password baru -> akun masuk', () async {
      final c = _container();
      final vm = c.read(forgotPasswordViewModelProvider.notifier);
      expect(await vm.sendCode('budi@gmail.com'), isNull);

      expect(await vm.verify(''), 'link_code_empty');
      expect(await vm.verify('999999'), 'link_code_invalid');
      expect(await vm.verify(DummyPasswordResetDataSource.expiredCode), 'link_code_expired');
      expect(await vm.verify(DummyPasswordResetDataSource.validCode), isNull);

      expect(await vm.reset('lemah'), isNotNull); // tidak memenuhi aturan password
      expect(await vm.reset('Haha771@@@@'), isNull);
      expect(c.read(authViewModelProvider), isNotNull); // langsung masuk
    });

    test('password baru tidak bisa diganti sebelum kode terbukti benar', () async {
      final c = _container();
      expect(await c.read(forgotPasswordViewModelProvider.notifier).reset('Haha771@@@@'), 'forgot_reset_expired');
    });
  });

  group('Saklar Verifikasi Dua Langkah', () {
    test('wajib punya email; lalu hidup / mati tersimpan di akun', () async {
      final c = _container();
      final auth = c.read(authViewModelProvider.notifier);
      final vm = c.read(securityViewModelProvider.notifier);

      auth.setUser(const AppUser(id: 'u1', name: 'Budi', phone: '+6281234567890')); // daftar lewat nomor, belum ada email
      expect(await vm.setTwoStep(true), 'twostep_need_email');
      expect(c.read(authViewModelProvider)!.twoStep, isFalse);

      auth.setUser(const AppUser(id: 'u1', name: 'Budi', email: 'budi@gmail.com'));
      expect(await vm.setTwoStep(true), isNull);
      expect(c.read(authViewModelProvider)!.twoStep, isTrue);
      expect(await vm.setTwoStep(false), isNull);
      expect(c.read(authViewModelProvider)!.twoStep, isFalse);
    });
  });
}
