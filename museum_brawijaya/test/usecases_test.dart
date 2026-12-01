// Lapisan DOMAIN: use case diuji dengan repository PALSU (mock), tanpa data dummy, tanpa UI.
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/features/access/domain/repositories/access_repository.dart';
import 'package:museum_brawijaya/features/access/domain/usecases/verify_access_code.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/register_user.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/submit_contact.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/verify_code.dart';
import 'package:museum_brawijaya/features/feedback/domain/usecases/validate_feedback.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/domain/usecases/filter_history_items.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/ticket_history_filter.dart';
import 'package:museum_brawijaya/features/ticket/domain/repositories/ticket_repository.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/create_order.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/filter_ticket_history.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/group_orders_by_week.dart';

/// Repository palsu: mencatat berapa kali dipanggil.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.taken = const {}, this.validCode = '123456'});
  final Set<String> taken;
  final String validCode;
  int checks = 0;
  int sent = 0;
  int registered = 0;

  @override
  Future<bool> isContactRegistered({required bool isPhone, required String contact}) async {
    checks++;
    return taken.contains(contact);
  }

  @override
  Future<void> sendVerificationCode({required bool isPhone, required String contact}) async => sent++;

  @override
  Future<bool> verifyCode({required String contact, required String code}) async => code == validCode;

  @override
  Future<AppUser> register(RegistrationRequest request) async {
    registered++;
    return AppUser(id: 'fake_1', name: request.name);
  }
}

class FakeAccessRepository implements AccessRepository {
  int calls = 0;
  @override
  Future<bool> verifyAccessCode({required String userId, required String code}) async {
    calls++;
    return code == 'BENAR12345';
  }

  @override
  Future<DateTime?> loadUnlockExpiry(String userId) async => null;

  @override
  Future<void> saveUnlockExpiry(String userId, DateTime expiresAt) async {}

  @override
  Future<void> clearUnlock(String userId) async {}
}

class FakeTicketRepository implements TicketRepository {
  Order? last;

  @override
  Future<Order> createOrder({
    required String userId,
    required String customerName,
    required String typeKey,
    required int count,
    required PayType pay,
  }) async {
    return last = Order(
      userId: userId,
      typeKey: typeKey,
      count: count,
      pay: pay,
      total: count * 10000,
      name: customerName,
      createdAt: DateTime(2026, 11, 12),
      accessCode: 'FAKECODE12',
      transactionId: '1',
    );
  }

  @override
  Future<void> confirmPayment(Order order) async {}

  @override
  Future<List<Order>> getPaidOrders(String userId) async => const [];

  @override
  Future<List<Order>> getOrderHistory(String userId) async => const [];
}

Order _order(String id, DateTime at, {PayType pay = PayType.qr, String type = 'booking_title', int count = 2}) => Order(
      userId: 'u1',
      typeKey: type,
      count: count,
      pay: pay,
      total: count * 10000,
      name: 'Budi',
      createdAt: at,
      accessCode: 'CODE$id',
      transactionId: id,
    );

void main() {
  group('SubmitContact', () {
    test('format salah -> berhenti sebelum memanggil repository', () async {
      final repo = FakeAuthRepository();
      final result = await SubmitContact(repo)(isPhone: false, email: 'salah', phone: '', country: kCountries.first);
      expect(result.errorKey, 'email_invalid');
      expect(repo.checks, 0);
      expect(repo.sent, 0);
    });

    test('sudah terdaftar -> ditolak, kode tidak dikirim', () async {
      final repo = FakeAuthRepository(taken: {'budi123@gmail.com'});
      final result = await SubmitContact(repo)(isPhone: false, email: 'budi123@gmail.com', phone: '', country: kCountries.first);
      expect(result.errorKey, 'email_taken');
      expect(repo.sent, 0);
    });

    test('lolos -> kode dikirim ke tujuan yang sudah dinormalkan', () async {
      final repo = FakeAuthRepository();
      final result = await SubmitContact(repo)(isPhone: true, email: '', phone: '081234567890', country: kCountries.first);
      expect(result.isOk, isTrue);
      expect(result.contact, '+6281234567890');
      expect(result.cleanedPhone, '81234567890');
      expect(repo.sent, 1);
    });
  });

  group('VerifyCode & RegisterUser', () {
    test('VerifyCode: kosong / salah / benar', () async {
      final useCase = VerifyCode(FakeAuthRepository());
      expect(await useCase(contact: 'a', code: ' '), 'code_empty');
      expect(await useCase(contact: 'a', code: '000000'), 'code_invalid');
      expect(await useCase(contact: 'a', code: '123456'), isNull);
    });

    test('RegisterUser: password lemah tidak sampai ke repository', () async {
      final repo = FakeAuthRepository();
      final request = RegistrationRequest(
        name: 'Budi Santoso',
        isPhone: false,
        email: 'budi123@gmail.com',
        country: kCountries.first,
        phone: '',
        password: 'abc',
      );
      final weak = await RegisterUser(repo)(request);
      expect(weak.errorKey, 'name_short');
      expect(repo.registered, 0);

      final strong = await RegisterUser(repo)(RegistrationRequest(
        name: request.name,
        isPhone: false,
        email: request.email,
        country: request.country,
        phone: '',
        password: 'Abcdef123!',
      ));
      expect(strong.isSuccess, isTrue);
      expect(strong.user?.name, 'Budi Santoso');
      expect(repo.registered, 1);
    });
  });

  group('VerifyAccessCode', () {
    test('kode kosong ditolak tanpa memanggil repository', () async {
      final repo = FakeAccessRepository();
      expect(await VerifyAccessCode(repo)(userId: 'u1', code: '   '), isFalse);
      expect(repo.calls, 0);
    });

    test('kode dipangkas lalu diperiksa repository', () async {
      final repo = FakeAccessRepository();
      expect(await VerifyAccessCode(repo)(userId: 'u1', code: '  BENAR12345 '), isTrue);
      expect(repo.calls, 1);
    });
  });

  group('CreateOrder', () {
    test('jumlah < 1 atau cara bayar kosong -> ArgumentError', () async {
      final useCase = CreateOrder(FakeTicketRepository());
      await expectLater(useCase(userId: 'u1', customerName: 'Budi', count: 0, pay: PayType.cash), throwsArgumentError);
      await expectLater(useCase(userId: 'u1', customerName: 'Budi', count: 1, pay: null), throwsArgumentError);
    });

    test('valid -> pesanan dibuat dengan jenis tiket mandiri', () async {
      final repo = FakeTicketRepository();
      final order = await CreateOrder(repo)(userId: 'u1', customerName: 'Budi', count: 2, pay: PayType.qr);
      expect(order.typeKey, 'booking_title');
      expect(order.total, 20000);
      expect(repo.last, same(order));
    });
  });

  group('FilterHistoryItems & ValidateFeedback', () {
    const items = [
      HistoryItem(id: 'a', name: 'Bambu Runcing', category: HistoryCategory.weapon, year: 1945, image: 'a.jpg'),
      HistoryItem(id: 'b', name: 'Perahu Sungai', category: HistoryCategory.vehicle, year: 1947, image: 'b.jpg'),
    ];

    test('keyword + jenis digabung (AND)', () {
      const filter = FilterHistoryItems();
      expect(filter(items).length, 2);
      expect(filter(items, query: 'perahu').map((e) => e.id), ['b']);
      expect(filter(items, query: 'perahu', category: HistoryCategory.weapon), isEmpty);
      expect(filter(items, category: HistoryCategory.weapon).map((e) => e.id), ['a']);
    });

    test('ValidateFeedback', () {
      const validate = ValidateFeedback();
      expect(validate(review: ' ').isValid, isFalse); // teks ulasan wajib diisi
      expect(validate(review: ' ').emptyReview, isTrue);
      expect(validate(review: 'Bagus').isValid, isTrue); // foto boleh kosong
    });
  });

  group('Order: masa berlaku kode akses (sampai 23.59)', () {
    final order = _order('1', DateTime(2026, 11, 12, 9, 30));

    test('aktif sepanjang hari pemesanan, termasuk 23.59', () {
      expect(order.isAccessActiveAt(DateTime(2026, 11, 12, 9, 31)), isTrue);
      expect(order.isAccessActiveAt(DateTime(2026, 11, 12, 23, 59, 59)), isTrue);
    });

    test('kedaluwarsa setelah lewat tengah malam', () {
      expect(order.isAccessActiveAt(DateTime(2026, 11, 13, 0, 0)), isFalse);
      expect(order.daysAgo(DateTime(2026, 11, 13, 0, 0)), 1);
    });

    test('jam yang mundur tidak menghasilkan umur negatif', () {
      expect(order.daysAgo(DateTime(2026, 11, 1)), 0);
    });
  });

  group('FilterTicketHistory & GroupOrdersByWeek', () {
    final now = DateTime(2026, 11, 12, 10);
    final today = _order('a', DateTime(2026, 11, 12, 8), pay: PayType.cash);
    final threeDays = _order('b', DateTime(2026, 11, 9, 20)); // 3 hari lalu
    final sevenDays = _order('c', DateTime(2026, 11, 5, 7)); // tepat 7 hari lalu
    final eightDays = _order('d', DateTime(2026, 11, 4, 7), type: 'guide_title'); // 8 hari lalu
    final twentyDays = _order('e', DateTime(2026, 10, 23, 7)); // 20 hari lalu
    final fortyDays = _order('f', DateTime(2026, 10, 3, 7)); // 40 hari lalu
    final all = [fortyDays, today, twentyDays, threeDays, eightDays, sevenDays];

    List<String> ids(Iterable<Order> orders) => orders.map((o) => o.transactionId).toList();

    test('rentang waktu kumulatif, terbaru di atas', () {
      const filter = FilterTicketHistory();
      expect(ids(filter(all, now: now, filter: const TicketHistoryFilter())), ['a']);
      expect(
        ids(filter(all, now: now, filter: const TicketHistoryFilter(range: TicketHistoryRange.week))),
        ['a', 'b', 'c'],
      );
      expect(
        ids(filter(all, now: now, filter: const TicketHistoryFilter(range: TicketHistoryRange.month))),
        ['a', 'b', 'c', 'd', 'e'],
      );
    });

    test('filter jenis tiket dan cara bayar digabung (AND)', () {
      const filter = FilterTicketHistory();
      const month = TicketHistoryFilter(range: TicketHistoryRange.month);
      expect(ids(filter(all, now: now, filter: month.copyWith(type: TicketTypeFilter.guided))), ['d']);
      expect(ids(filter(all, now: now, filter: month.copyWith(type: TicketTypeFilter.selfGuided))), ['a', 'b', 'c', 'e']);
      expect(ids(filter(all, now: now, filter: month.copyWith(pay: PayType.cash))), ['a']);
      expect(ids(filter(all, now: now, filter: month.copyWith(pay: PayType.cash, type: TicketTypeFilter.guided))), isEmpty);
      expect(ids(filter(all, now: now, filter: month.copyWith(pay: PayType.cash).copyWith(clearPay: true))), ['a', 'b', 'c', 'd', 'e']);
    });

    test('pengelompokan: hari ini, 1 minggu lalu (1-7 hari), 2 minggu lalu (8-14 hari), dst', () {
      const group = GroupOrdersByWeek();
      final sections = group([today, threeDays, sevenDays, eightDays, twentyDays, fortyDays], now: now);
      expect(sections.map((s) => s.weeksAgo), [0, 1, 2, 3, 6]);
      expect(ids(sections[1].orders), ['b', 'c']);
      expect(ids(sections[2].orders), ['d']);
      expect(group(const [], now: now), isEmpty);
    });
  });
}
