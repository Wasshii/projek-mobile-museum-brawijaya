// Lapisan PRESENTATION: ViewModel (Riverpod Notifier) diuji lewat ProviderContainer, tanpa UI.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/dummy_auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/sign_up_view_model.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/dummy_feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/feedback_view_model.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/domain/repositories/history_repository.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/browse_state.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/collection_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/history_list_view_model.dart';
import 'package:museum_brawijaya/features/history/presentation/controllers/saved_items_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/booking_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/payment_view_model.dart';

/// Mendaftarkan container agar dibuang saat tes selesai.
/// Untuk mengganti provider dengan objek palsu, buat dulu:
///   _track(ProviderContainer(overrides: [xxxProvider.overrideWithValue(...)]))
ProviderContainer _track(ProviderContainer c) {
  addTearDown(c.dispose);
  return c;
}

/// Container baru tanpa override.
ProviderContainer _container() => _track(ProviderContainer());

/// Provider `autoDispose` hanya hidup selama ada pendengar (di aplikasi: halaman yang sedang tampil).
/// Di tes, kita memasang satu pendengar supaya state tidak dibuang di tengah tes.
void _keepAlive(ProviderContainer c, dynamic provider) {
  final sub = c.listen(provider, (previous, next) {});
  addTearDown(sub.close);
}

/// Menunggu pemanggilan async ke repository dummy selesai.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void _signIn(ProviderContainer c, [String id = 'u1']) {
  c
      .read(authViewModelProvider.notifier)
      .setUser(AppUser(id: id, name: 'Budi Santoso'));
}

/// Repository PALSU: bukti bahwa ViewModel tidak peduli dari mana data berasal.
class _FakeHistoryRepository implements HistoryRepository {
  static const items = [
    HistoryItem(
        id: 'x1',
        name: 'Benda Palsu Satu',
        category: HistoryCategory.map,
        year: 1950,
        image: 'x1.jpg'),
    HistoryItem(
        id: 'x2',
        name: 'Benda Palsu Dua',
        category: HistoryCategory.map,
        year: 1951,
        image: 'x2.jpg'),
  ];

  @override
  Future<List<HistoryItem>> getItems() async => items;

  @override
  Future<Set<String>> getSavedIds(String userId) async => <String>{};

  @override
  Future<bool> toggleSaved(
          {required String userId, required String itemId}) async =>
      true;
}

void main() {
  group('AuthViewModel', () {
    test('login & logout', () {
      final c = _container();
      expect(c.read(authViewModelProvider), isNull);
      expect(c.read(currentUserIdProvider), kGuestUserId);

      _signIn(c);
      expect(c.read(authViewModelProvider.notifier).isLoggedIn, isTrue);
      expect(c.read(currentUserIdProvider), 'u1');
      expect(c.read(currentUserNameProvider), 'Budi Santoso');

      c.read(authViewModelProvider.notifier).logout();
      expect(c.read(currentUserIdProvider), kGuestUserId);
    });
  });

  group('SignUpViewModel', () {
    test('alur lengkap: kontak -> kode -> password -> akun aktif', () async {
      final c = _container();
      final signUp = c.read(signUpViewModelProvider.notifier);
      signUp.start('Budi Santoso Putra');

      expect(
          await signUp.submitContact(
              isPhone: false, email: 'admin01@gmail.com', phone: ''),
          'email_taken');
      expect(
          await signUp.submitContact(
              isPhone: true, email: '', phone: '081234567890'),
          'phone_taken');
      expect(
          await signUp.submitContact(
              isPhone: false, email: 'baru123@gmail.com', phone: ''),
          isNull);
      expect(c.read(signUpViewModelProvider).contact, 'baru123@gmail.com');

      expect(await signUp.verifyCode(''), 'code_empty');
      expect(await signUp.verifyCode('000000'), 'code_invalid');
      expect(await signUp.verifyCode(DummyAuthDataSource.validCode), isNull);

      expect(await signUp.register('abc'), 'name_short');
      expect(c.read(authViewModelProvider), isNull);
      expect(await signUp.register('Abcdef123!'), isNull);
      expect(c.read(authViewModelProvider)?.name, 'Budi Santoso Putra');
    });
  });

  group('BookingViewModel', () {
    test('total mengikuti jumlah; valid hanya bila jumlah & pembayaran terisi',
        () async {
      final c = _container();
      _signIn(c);
      _keepAlive(c, bookingViewModelProvider);
      final vm = c.read(bookingViewModelProvider.notifier);
      expect(c.read(bookingViewModelProvider).isValid, isFalse);

      vm.setCountText('3');
      expect(c.read(bookingViewModelProvider).total, 30000);
      expect(c.read(bookingViewModelProvider).isValid,
          isFalse); // belum pilih pembayaran

      vm.selectPayment(PayType.cash);
      expect(c.read(bookingViewModelProvider).isValid, isTrue);

      final order = await vm.createOrder();
      expect(order.userId, 'u1');
      expect(order.name, 'Budi Santoso');
      expect(order.count, 3);
      expect(order.pay, PayType.cash);
    });

    test('teks bukan angka dihitung 0', () {
      final c = _container();
      _keepAlive(c, bookingViewModelProvider);
      c.read(bookingViewModelProvider.notifier).setCountText('');
      expect(c.read(bookingViewModelProvider).count, 0);
      expect(c.read(bookingViewModelProvider).hasCount, isFalse);
    });
  });

  group('PaymentViewModel + AccessViewModel', () {
    test('setelah lunas, kode akses membuka fitur', () async {
      // Tunggu 0 detik (bukan 10) supaya tes cepat: provider konfigurasi diganti lewat override.
      final c = _track(ProviderContainer(
          overrides: [paymentWaitSecondsProvider.overrideWithValue(0)]));
      _signIn(c);

      final order = await c.read(ticketRepositoryProvider).createOrder(
            userId: 'u1',
            customerName: 'Budi Santoso',
            typeKey: 'booking_title',
            count: 1,
            pay: PayType.cash,
          );
      final access = c.read(accessViewModelProvider.notifier);

      // sebelum bayar: kode ditolak
      expect(await access.submitCode(order.accessCode), isFalse);
      expect(access.isUnlocked, isFalse);

      _keepAlive(c, paymentViewModelProvider(order)); // dibuat -> timer mulai
      await _settle();
      expect(c.read(paymentViewModelProvider(order)).isPaid, isTrue);

      expect(await access.submitCode('  '), isFalse); // kosong
      expect(await access.submitCode(order.accessCode), isTrue);
      expect(access.isUnlocked, isTrue);

      // akun lain tidak ikut terbuka
      c
          .read(authViewModelProvider.notifier)
          .setUser(const AppUser(id: 'u2', name: 'Orang Lain'));
      expect(access.isUnlocked, isFalse);
    });

    test('hitung mundur QR berjalan dan berhenti saat stop()', () async {
      final c = _track(ProviderContainer(overrides: [
        paymentWaitSecondsProvider.overrideWithValue(60),
        qrExpirySecondsProvider.overrideWithValue(300),
      ]));
      _signIn(c);
      final order = await c.read(ticketRepositoryProvider).createOrder(
            userId: 'u1',
            customerName: 'Budi',
            typeKey: 'booking_title',
            count: 1,
            pay: PayType.qr,
          );
      _keepAlive(c, paymentViewModelProvider(order));
      expect(c.read(paymentViewModelProvider(order)).secondsLeft, 300);

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(
          c.read(paymentViewModelProvider(order)).secondsLeft, lessThan(300));

      c.read(paymentViewModelProvider(order).notifier).stop();
      final frozen = c.read(paymentViewModelProvider(order)).secondsLeft;
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(c.read(paymentViewModelProvider(order)).secondsLeft, frozen);
    });

    test('requestGate menaikkan penghitung', () {
      final c = _container();
      final before = c.read(accessViewModelProvider).gateRequests;
      c.read(accessViewModelProvider.notifier).requestGate();
      expect(c.read(accessViewModelProvider).gateRequests, before + 1);
    });
  });

  group('HistoryListViewModel', () {
    test('filter jenis + pencarian + halaman', () async {
      final c = _container();
      _signIn(c);
      _keepAlive(c, historyListViewModelProvider);
      expect(c.read(historyListViewModelProvider).isLoading, isTrue);
      await _settle();
      expect(c.read(historyListViewModelProvider).isLoading, isFalse);

      final vm = c.read(historyListViewModelProvider.notifier);
      BrowseState state() => c.read(historyListViewModelProvider);

      // 24 benda, 10 per halaman -> 3 halaman (halaman terakhir berisi 4 benda)
      expect(state().totalPages, 3);
      expect(state().currentPage, 1);
      expect(state().pageItems.length, 10);

      vm.goToPage(3);
      expect(state().currentPage, 3);
      expect(state().pageItems.length, 4);

      vm.setCategory(HistoryCategory
          .weapon); // 6 senjata -> 1 halaman, kembali ke halaman 1
      expect(state().totalPages, 1);
      expect(state().currentPage, 1);

      vm.setQuery('bambu');
      expect(state().pageItems.map((e) => e.id), ['wpn_01']);

      vm.setCategory(
          HistoryCategory.currency); // keyword + jenis digabung (AND) -> kosong
      expect(state().totalPages, 0);
      expect(state().currentPage, 0);
      expect(state().pageItems, isEmpty);

      vm.setCategory(
          null); // tombol "Semua": keyword "bambu" tetap berlaku -> hanya Bambu Runcing
      expect(state().category, isNull);
      expect(state().pageItems.map((e) => e.id), ['wpn_01']);
    });

    test(
        'memakai repository PALSU lewat override (tanpa menyentuh kode ViewModel)',
        () async {
      final c = _track(ProviderContainer(overrides: [
        historyRepositoryProvider.overrideWithValue(_FakeHistoryRepository())
      ]));
      _signIn(c);
      _keepAlive(c, historyListViewModelProvider);
      await _settle();
      expect(c.read(historyListViewModelProvider).pageItems.map((e) => e.id),
          ['x1', 'x2']);
    });
  });

  group('SavedItemsViewModel', () {
    test('toggle memperbarui state & terpisah per akun', () async {
      final c = _container();
      _signIn(c);
      _keepAlive(c, savedItemsViewModelProvider);
      await _settle();
      // Catatan: saat provider dibangun ulang (akun berganti), Notifier dibuat ulang;
      // jadi selalu ambil lagi lewat `c.read(...notifier)`, jangan simpan referensi lama.
      SavedItemsViewModel vm() => c.read(savedItemsViewModelProvider.notifier);

      expect(c.read(savedItemsViewModelProvider).contains('veh_01'), isFalse);
      expect(await vm().toggle('veh_01'), isTrue);
      expect(c.read(savedItemsViewModelProvider).contains('veh_01'), isTrue);

      // ganti akun -> daftar dimuat ulang (akun lain belum menyimpan apa pun)
      _signIn(c, 'u2');
      await _settle();
      expect(c.read(savedItemsViewModelProvider).ids, isEmpty);

      // kembali ke akun pertama -> bookmark-nya masih ada di repository
      _signIn(c, 'u1');
      await _settle();
      expect(c.read(savedItemsViewModelProvider).contains('veh_01'), isTrue);

      expect(await vm().toggle('veh_01'), isFalse);
      expect(c.read(savedItemsViewModelProvider).contains('veh_01'), isFalse);
    });
  });

  group('Titik merah Koleksi Tersimpan', () {
    test(
        'muncul saat ada simpanan baru, hilang saat dilihat, dan hilang bila semua dihapus',
        () async {
      final c = _container();
      _signIn(c);
      _keepAlive(c, savedItemsViewModelProvider);
      await _settle();
      SavedItemsViewModel vm() => c.read(savedItemsViewModelProvider.notifier);
      bool dot() => c.read(savedItemsViewModelProvider).showDot;

      expect(dot(), isFalse); // belum ada koleksi
      await vm().toggle('veh_01');
      expect(dot(), isTrue); // simpanan baru

      vm().markSeen(); // Koleksi Tersimpan dibuka
      expect(dot(), isFalse);

      await vm().toggle('wpn_01');
      expect(dot(), isTrue);
      await vm().toggle('wpn_01');
      await vm().toggle('veh_01'); // semua dihapus
      expect(dot(), isFalse);
    });
  });

  group('CollectionViewModel', () {
    test('daftar adalah salinan saat dibuka; baris tidak hilang saat dihapus',
        () async {
      final c = _container();
      _signIn(c);
      final repo = c.read(historyRepositoryProvider);
      await repo.toggleSaved(userId: 'u1', itemId: 'veh_01');
      await repo.toggleSaved(userId: 'u1', itemId: 'wpn_01');

      _keepAlive(c, collectionViewModelProvider);
      _keepAlive(c, savedItemsViewModelProvider);
      await _settle();
      List<String> rows() => c
          .read(collectionViewModelProvider)
          .pageItems
          .map((e) => e.id)
          .toList();

      expect(c.read(collectionViewModelProvider).hasNoSavedItems, isFalse);
      expect(rows(), ['veh_01', 'wpn_01']);

      // hapus dari koleksi: ikon kosong, tetapi barisnya tetap ada
      expect(
          await c.read(savedItemsViewModelProvider.notifier).toggle('veh_01'),
          isFalse);
      expect(c.read(savedItemsViewModelProvider).contains('veh_01'), isFalse);
      expect(rows(), ['veh_01', 'wpn_01']);

      // halaman dibuka lagi (provider dibuat ulang) -> baris yang dihapus sudah hilang
      c.invalidate(collectionViewModelProvider);
      await _settle();
      expect(rows(), ['wpn_01']);
    });

    test('belum ada yang disimpan', () async {
      final c = _container();
      _signIn(c, 'baru');
      _keepAlive(c, collectionViewModelProvider);
      await _settle();
      expect(c.read(collectionViewModelProvider).hasNoSavedItems, isTrue);
      expect(c.read(collectionViewModelProvider).totalPages, 0);
    });
  });

  group('FeedbackViewModel', () {
    test('kirim -> terkirim -> edit -> dibalas admin -> hanya 1x per hari',
        () async {
      final ds = DummyFeedbackDataSource();
      final c = ProviderContainer(overrides: [
        sessionStoreProvider.overrideWithValue(MemorySessionStore()),
        feedbackDataSourceProvider.overrideWithValue(ds),
      ]);
      addTearDown(c.dispose);
      _signIn(c);
      _keepAlive(c, feedbackViewModelProvider);
      expect(c.read(feedbackViewModelProvider).stage, FeedbackStage.loading);
      await _settle();
      expect(c.read(feedbackViewModelProvider).stage, FeedbackStage.form);

      final vm = c.read(feedbackViewModelProvider.notifier);
      FeedbackState s() => c.read(feedbackViewModelProvider);

      // teks wajib diisi
      expect(await vm.submit('  '), isFalse);
      expect(s().errorKey, 'fb_review_required');

      // foto: maksimal 3, tidak ganda, bisa dihapus
      vm.addPhotos([
        '/tmp/a.jpg',
        '/tmp/b.jpg',
        '/tmp/b.jpg',
        '/tmp/c.jpg',
        '/tmp/d.jpg'
      ]);
      expect(s().photos, ['/tmp/a.jpg', '/tmp/b.jpg', '/tmp/c.jpg']);
      vm.removePhoto('/tmp/b.jpg');
      expect(s().photos.length, 2);

      // kirim -> halaman terkirim (belum dibalas)
      expect(await vm.submit('Pelayanannya ramah'), isTrue);
      expect(s().stage, FeedbackStage.submitted);
      expect(s().today!.review, 'Pelayanannya ramah');
      expect(s().today!.photos.length, 2);

      // edit: form terisi ulasan lama, lalu simpan
      vm.startEdit();
      expect(s().stage, FeedbackStage.form);
      expect(s().editing, isTrue);
      expect(s().initialReview, 'Pelayanannya ramah');
      expect(await vm.submit('Pelayanannya sangat ramah'), isTrue);
      expect(s().stage, FeedbackStage.submitted);
      expect(s().today!.review, 'Pelayanannya sangat ramah');

      // admin membalas -> tampilan berpindah ke "Until tomorrow!"
      ds.replyLatest('u1', 'Terima kasih');
      await vm.checkReply();
      expect(s().stage, FeedbackStage.closed);

      // dibuka lagi hari ini -> langsung "Until tomorrow!"
      c.invalidate(feedbackViewModelProvider);
      await _settle();
      expect(s().stage, FeedbackStage.closed);

      // akun lain masih boleh mengirim
      _signIn(c, 'u2');
      c.invalidate(feedbackViewModelProvider);
      await _settle();
      expect(s().stage, FeedbackStage.form);
    });
  });
}
