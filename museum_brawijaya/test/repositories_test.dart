// Lapisan DATA: repository (Impl) + data source dummy.
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/features/access/data/datasources/dummy_access_data_source.dart';
import 'package:museum_brawijaya/features/access/data/repositories/access_repository_impl.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/dummy_auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/history/data/datasources/dummy_history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/repositories/history_repository_impl.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/dummy_ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/repositories/ticket_repository_impl.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

void main() {
  group('AuthRepositoryImpl + DummyAuthDataSource', () {
    final repo = AuthRepositoryImpl(DummyAuthDataSource());

    test('email & telepon yang sudah terdaftar terdeteksi', () async {
      expect(await repo.isContactRegistered(isPhone: false, contact: 'admin01@gmail.com'), isTrue);
      expect(await repo.isContactRegistered(isPhone: true, contact: '+6281234567890'), isTrue);
      expect(await repo.isContactRegistered(isPhone: false, contact: 'belumada@gmail.com'), isFalse);
    });

    test('kode verifikasi', () async {
      expect(await repo.verifyCode(contact: 'x@gmail.com', code: DummyAuthDataSource.validCode), isTrue);
      expect(await repo.verifyCode(contact: 'x@gmail.com', code: '000000'), isFalse);
    });

    test('register menghasilkan entity akun dengan id unik', () async {
      final request = RegistrationRequest(
        name: 'Budi Santoso',
        isPhone: false,
        email: 'budi123@gmail.com',
        country: kCountries.first,
        phone: '',
        password: 'Abcdef123!',
      );
      final a = await repo.register(request);
      final b = await repo.register(request);
      expect(a.name, 'Budi Santoso');
      expect(a.email, 'budi123@gmail.com');
      expect(a.phone, isNull);
      expect(a.id, isNot(b.id));
    });
  });

  group('TicketRepositoryImpl + AccessRepositoryImpl', () {
    test('kode akses hanya berlaku setelah dibayar & hanya untuk pemiliknya', () async {
      final ticketDs = DummyTicketDataSource();
      final tickets = TicketRepositoryImpl(ticketDs);
      final access = AccessRepositoryImpl(DummyAccessDataSource(ticketDs));

      final order = await tickets.createOrder(
        userId: 'u1',
        customerName: 'Budi Santoso',
        typeKey: 'booking_title',
        count: 3,
        pay: PayType.qr,
      );
      expect(order.total, 30000);
      expect(order.pay, PayType.qr);
      expect(order.accessCode.length, 10);

      // belum dibayar -> belum berlaku
      expect(await access.verifyAccessCode(userId: 'u1', code: order.accessCode), isFalse);
      expect(await tickets.getPaidOrders('u1'), isEmpty);

      await tickets.confirmPayment(order);
      expect(await access.verifyAccessCode(userId: 'u1', code: order.accessCode), isTrue);
      expect(await access.verifyAccessCode(userId: 'u2', code: order.accessCode), isFalse); // akun lain
      expect(await access.verifyAccessCode(userId: 'u1', code: 'salah12345'), isFalse);

      // konfirmasi dua kali tidak menggandakan pesanan
      await tickets.confirmPayment(order);
      expect((await tickets.getPaidOrders('u1')).length, 1);
    });
  });

  group('HistoryRepositoryImpl + DummyHistoryDataSource', () {
    test('DTO dipetakan menjadi entity & toggleSaved per akun', () async {
      final repo = HistoryRepositoryImpl(DummyHistoryDataSource());
      final items = await repo.getItems();
      expect(items.length, 24);
      expect(items.first.id, 'veh_01');
      expect(items.first.image, 'mobil_de_soto.jpg'); // nama file foto contoh (foto dari server berupa URL / path)

      expect(await repo.toggleSaved(userId: 'u1', itemId: 'veh_01'), isTrue); // tersimpan
      expect(await repo.getSavedIds('u1'), {'veh_01'});
      expect(await repo.getSavedIds('u2'), isEmpty); // akun lain tidak ikut

      expect(await repo.toggleSaved(userId: 'u1', itemId: 'veh_01'), isFalse); // dihapus
      expect(await repo.getSavedIds('u1'), isEmpty);
    });
  });
}
