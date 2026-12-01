import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/ticket_pricing.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';

/// Isian form pemesanan.
class BookingState {
  const BookingState({this.count = 0, this.pay, this.typeKey = kSelfGuidedTypeKey});

  final int count;
  final PayType? pay;

  /// Jenis tiket: [kSelfGuidedTypeKey] (mandiri) atau [kGuideTypeKey] (pemandu).
  final String typeKey;
  bool get isGuide => typeKey == kGuideTypeKey;

  /// Total pembayaran (berubah mengikuti jumlah tiket).
  int get total => TicketPricing.totalFor(typeKey, count);

  bool get hasCount => count >= 1;
  bool get hasPayment => pay != null;
  bool get isValid => hasCount && hasPayment;

  BookingState copyWith({int? count, PayType? pay, String? typeKey}) =>
      BookingState(count: count ?? this.count, pay: pay ?? this.pay, typeKey: typeKey ?? this.typeKey);
}

/// Form pemesanan tiket mandiri: jumlah, cara bayar, total, dan pembuatan pesanan
/// (aturan pembuatan pesanan ada di use case CreateOrder).
class BookingViewModel extends Notifier<BookingState> {
  @override
  BookingState build() => const BookingState();

  /// Dipanggil setiap isi kolom jumlah berubah ("" atau bukan angka dihitung 0).
  void setCountText(String text) => state = state.copyWith(count: int.tryParse(text) ?? 0);

  void selectPayment(PayType type) => state = state.copyWith(pay: type);

  /// Pilih jenis tiket: true = pemandu (Guide), false = mandiri.
  void setGuide({required bool guide}) => state = state.copyWith(typeKey: guide ? kGuideTypeKey : kSelfGuidedTypeKey);

  /// Membuat pesanan (hanya bila [BookingState.isValid]).
  Future<Order> createOrder() async {
    final auth = ref.read(authViewModelProvider.notifier);
    final activity = ref.read(ticketActivityProvider.notifier); // diambil sebelum await (halaman bisa ditutup)
    final order = await ref.read(createOrderProvider)(
      userId: auth.userId,
      customerName: auth.userName,
      count: state.count,
      pay: state.pay,
      typeKey: state.typeKey,
    );
    // Pesanan baru berstatus pending: titik merah muncul sampai dibayar / dilihat di Riwayat Tiket
    activity
      ..markUnseen()
      ..refresh().ignore();
    return order;
  }
}

/// `autoDispose`: state form dibuang otomatis saat halaman ditutup.
final bookingViewModelProvider =
    NotifierProvider.autoDispose<BookingViewModel, BookingState>(BookingViewModel.new);
