import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';

enum PaymentStatus { waiting, paid }

class PaymentState {
  const PaymentState({required this.secondsLeft, this.status = PaymentStatus.waiting});

  /// Sisa waktu QR sebelum kedaluwarsa (detik).
  final int secondsLeft;
  final PaymentStatus status;

  bool get isPaid => status == PaymentStatus.paid;

  PaymentState copyWith({int? secondsLeft, PaymentStatus? status}) =>
      PaymentState(secondsLeft: secondsLeft ?? this.secondsLeft, status: status ?? this.status);
}

/// Jeda sebelum pembayaran dianggap berhasil (detik). Bisa diganti saat tes.
final paymentWaitSecondsProvider = Provider<int>((ref) => 10);

/// Batas waktu QR (detik): 5 menit.
final qrExpirySecondsProvider = Provider<int>((ref) => 300);

/// Proses pembayaran satu pesanan [order].
///
/// SIMULASI (dummy): pembayaran dianggap berhasil otomatis setelah
/// [paymentWaitSecondsProvider] detik. Untuk QR, hitung mundur kedaluwarsa berjalan sendiri.
///
/// TODO(integrasi): ganti timer itu dengan pengecekan status pembayaran ke server
/// (polling / push), lalu panggil [_complete] saat server menyatakan LUNAS.
class PaymentViewModel extends Notifier<PaymentState> {
  PaymentViewModel(this.order);

  final Order order;

  Timer? _wait;
  Timer? _tick;
  Timer? _poll; // Tunai: cek ke server sampai admin mengonfirmasi

  /// Titik merah menu samping (diambil sekali supaya aman dipakai setelah halaman ditutup).
  late final TicketActivityViewModel _activity = ref.read(ticketActivityProvider.notifier);

  bool get isQr => order.pay == PayType.qr;

  @override
  PaymentState build() {
    _activity; // diambil sekarang, selagi halaman masih terbuka
    var disposed = false;
    ref.onDispose(() {
      disposed = true;
      stop();
    });

    _wait = Timer(Duration(seconds: ref.read(paymentWaitSecondsProvider)), () {
      // QRIS: simulasi bayar berhasil. Tunai: tunggu admin menyetujui di web.
      if (isQr) {
        unawaited(_complete(() => disposed));
      } else {
        _startPolling(() => disposed);
      }
    });
    if (isQr) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!disposed && state.secondsLeft > 0) {
          state = state.copyWith(secondsLeft: state.secondsLeft - 1);
        }
      });
    }
    return PaymentState(secondsLeft: ref.read(qrExpirySecondsProvider));
  }

  /// Cancel / keluar sebelum lunas: hentikan semua penghitung waktu.
  void stop() {
    _wait?.cancel();
    _tick?.cancel();
    _poll?.cancel();
  }

  /// Pengguna menekan Cancel: semua pewaktu dihentikan, lalu pesanan dibatalkan di server
  /// (status menjadi "Dibatalkan": tetap tercatat sebagai bukti, tidak dihitung sebagai pemasukan).
  Future<void> cancel() async {
    stop();
    final orderStatus = ref.read(orderStatusDataSourceProvider);
    final activity = _activity;
    try {
      await orderStatus.cancel(order.transactionId);
    } on Exception {
      // Gagal sesaat (sinyal hilang) atau sudah dibayar: pengguna tetap diarahkan keluar.
    }
    // Pembayaran dibatalkan = aktivitas baru di Riwayat Tiket
    activity
      ..markUnseen()
      ..refresh().ignore();
  }

  /// Tunai: tanya server tiap 4 detik apakah pesanan sudah dikonfirmasi admin.
  /// (Mode dummy: orderStatusDataSourceProvider langsung menjawab "lunas".)
  void _startPolling(bool Function() isDisposed) {
    Future<void> check() async {
      if (isDisposed()) return;
      var paid = false;
      try {
        paid = await ref.read(orderStatusDataSourceProvider).isPaid(order.transactionId);
      } on Exception {
        paid = false; // gagal sesaat: dicoba lagi pada pengecekan berikutnya
      }
      if (isDisposed() || !paid) return;
      _poll?.cancel();
      try {
        await ref.read(ticketRepositoryProvider).confirmPayment(order); // dummy: tandai lunas
      } on Exception {
        // Mode server: sudah lunas di server, tidak perlu ditandai lagi.
      }
      unawaited(_activity.refresh()); // sudah lunas: tidak lagi "belum dibayar"
      if (isDisposed()) return;
      state = state.copyWith(status: PaymentStatus.paid);
    }

    unawaited(check());
    _poll = Timer.periodic(const Duration(seconds: 4), (_) => unawaited(check()));
  }

  Future<void> _complete(bool Function() isDisposed) async {
    _tick?.cancel();
    if (isDisposed()) return;
    try {
      await ref.read(ticketRepositoryProvider).confirmPayment(order);
    } on Exception {
      // TODO(integrasi): tampilkan pesan gagal bayar. Dummy tidak pernah gagal.
      return;
    }
    unawaited(_activity.refresh()); // sudah lunas: tidak lagi "belum dibayar"
    if (isDisposed()) return;
    state = state.copyWith(status: PaymentStatus.paid);
  }
}

/// `family` + `autoDispose`: satu ViewModel per pesanan, dibuang saat halaman ditutup
/// (timer ikut berhenti lewat `ref.onDispose`).
final paymentViewModelProvider =
    NotifierProvider.autoDispose.family<PaymentViewModel, PaymentState, Order>(PaymentViewModel.new);
