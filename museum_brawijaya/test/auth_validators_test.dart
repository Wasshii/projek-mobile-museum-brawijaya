import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators.nameError', () {
    test('kosong -> name_empty', () => expect(AuthValidators.nameError('   '), 'name_empty'));
    test('kurang dari 10 karakter -> name_short', () => expect(AuthValidators.nameError('Budi'), 'name_short'));
    test('10 karakter atau lebih -> valid', () => expect(AuthValidators.nameError('Budi Santoso'), isNull));
  });

  group('AuthValidators.contactFormatError', () {
    test('email gmail huruf kecil valid', () {
      expect(AuthValidators.contactFormatError(isPhone: false, email: 'admin01@gmail.com', phone: ''), isNull);
    });
    test('email dengan huruf besar tidak valid', () {
      expect(AuthValidators.contactFormatError(isPhone: false, email: 'Admin01@gmail.com', phone: ''), 'email_invalid');
    });
    test('email kurang dari 6 karakter sebelum @ tidak valid', () {
      expect(AuthValidators.contactFormatError(isPhone: false, email: 'abc@gmail.com', phone: ''), 'email_invalid');
    });
    test('telepon kosong', () {
      expect(AuthValidators.contactFormatError(isPhone: true, email: '', phone: ''), 'phone_empty');
    });
    test('telepon terlalu pendek', () {
      expect(AuthValidators.contactFormatError(isPhone: true, email: '', phone: '0812'), 'phone_invalid');
    });
    test('telepon valid, angka 0 di depan dibuang', () {
      expect(AuthValidators.contactFormatError(isPhone: true, email: '', phone: '081234567890'), isNull);
      expect(AuthValidators.cleanPhone('081234567890'), '81234567890');
    });
  });

  group('AuthValidators.passwordError', () {
    test('kosong', () => expect(AuthValidators.passwordError(''), 'pw_empty'));
    test('terlalu pendek', () => expect(AuthValidators.passwordError('Ab1!'), 'name_short'));
    test('tanpa angka & simbol -> lemah', () => expect(AuthValidators.passwordError('abcdefghijk'), 'pw_weak'));
    test('huruf + angka + simbol -> valid', () => expect(AuthValidators.passwordError('Abcdef123!'), isNull));
  });
}
