// Menautkan email / nomor telepon (Profil > Keamanan): validator, use case, ViewModel.
// Dijalankan dengan:  flutter test --dart-define=USE_DUMMY=true
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/account/data/datasources/dummy_contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/data/repositories/contact_link_repository_impl.dart';
import 'package:museum_brawijaya/features/account/domain/usecases/confirm_contact_link.dart';
import 'package:museum_brawijaya/features/account/domain/usecases/request_contact_link.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/profile/domain/phone_format.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/contact_link_view_model.dart';

void main() {
  group('Validator penautan', () {
    test('nomor telepon: kosong, kurang dari 10, lebih dari 13, dan valid', () {
      expect(AuthValidators.linkPhoneError(''), 'link_phone_empty');
      expect(AuthValidators.linkPhoneError('081234567'), 'link_phone_range'); // 9 digit
      expect(AuthValidators.linkPhoneError('08123456789012'), 'link_phone_range'); // 14 digit
      expect(AuthValidators.linkPhoneError('0812345678'), isNull); // 10 digit
      expect(AuthValidators.linkPhoneError('0812345678901'), isNull); // 13 digit
    });

    test('email: kosong, salah format, dan valid', () {
      expect(AuthValidators.linkEmailError('  '), 'link_email_empty');
      expect(AuthValidators.linkEmailError('abc'), 'email_invalid');
      expect(AuthValidators.linkEmailError('ichiro99@gmail.com'), isNull);
    });
  });

  test('formatPhone: tampilan rapi', () {
    expect(formatPhone('+6281271625513'), '+62 0812-7162-5513');
    expect(formatPhone('+12025550123'), '+1 202-555-0123');
  });

  group('Use case penautan (data contoh)', () {
    final repo = ContactLinkRepositoryImpl(DummyContactLinkDataSource());
    final request = RequestContactLink(repo);
    final confirm = ConfirmContactLink(repo);

    test('nomor yang sudah dipakai akun lain ditolak', () async {
      final r = await request(isPhone: true, email: '', phone: '081234567890', country: kCountries.first);
      expect(r.errorKey, 'phone_taken');
    });

    test('nomor valid diterima dan diberi kode negara', () async {
      final r = await request(isPhone: true, email: '', phone: '081234567891', country: kCountries.first);
      expect(r.isOk, isTrue);
      expect(r.contact, '+6281234567891');
    });

    test('kode: kosong, salah, kedaluwarsa, benar', () async {
      Future<ContactLinkResult> go(String code) => confirm(isPhone: true, contact: '+6281234567891', code: code);
      expect((await go('')).errorKey, 'link_code_empty');
      expect((await go('123456')).errorKey, 'link_code_invalid');
      expect((await go(DummyContactLinkDataSource.expiredCode)).errorKey, 'link_code_expired');
      expect((await go(DummyContactLinkDataSource.validCode)).contact, '+6281234567891');
    });
  });

  test('ViewModel: kode benar -> akun aktif memakai nomor baru', () async {
    final c = ProviderContainer(overrides: [
      sessionStoreProvider.overrideWithValue(MemorySessionStore()),
      contactLinkDataSourceProvider.overrideWithValue(DummyContactLinkDataSource()),
    ]);
    addTearDown(c.dispose);

    c.read(authViewModelProvider.notifier).setUser(const AppUser(id: '1', name: 'Fernanda Ichiro', email: 'ichiro99@gmail.com'));
    final vm = c.read(contactLinkViewModelProvider.notifier);
    vm.start(isPhone: true);

    expect(await vm.submitContact(email: '', phone: ''), 'link_phone_empty');
    expect(await vm.submitContact(email: '', phone: '0812'), 'link_phone_range');
    expect(await vm.submitContact(email: '', phone: '081234567891'), isNull);
    expect(await vm.confirm('999999'), 'link_code_invalid');
    expect(await vm.confirm(''), 'link_code_empty');
    expect(await vm.confirm(DummyContactLinkDataSource.validCode), isNull);

    final user = c.read(authViewModelProvider)!;
    expect(user.phone, '+6281234567891');
    expect(user.email, 'ichiro99@gmail.com'); // email lama tidak berubah
  });
}
