import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/utils/date_range_filter.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/filter_orders.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/group_orders_by_day.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';

/// Lama kerangka berkilau tampil setiap kali daftar dimuat. Provider supaya tes bisa menjadikannya nol.
final ticketHistoryLoadingTimeProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1500));

class TicketHistoryState {
  const TicketHistoryState({
    this.isBusy = true,
    this.failed = false,
    this.orders = const [],
    this.status,
    this.date,
    this.typeKey,
    required this.now,
  });

  /// true = sedang memuat: tampil kerangka berkilau.
  final bool isBusy;
  final bool failed;

  /// SEMUA pesanan akun ini (belum dibayar, lunas, dibatalkan), belum difilter.
  final List<Order> orders;

  final OrderStatus? status;
  final DateRangeFilter? date;
  final String? typeKey;
  final DateTime now;

  bool get hasFilter => status != null || date != null || typeKey != null;

  List<Order> get filtered => filterOrders(orders, status: status, date: date, typeKey: typeKey);

  List<OrderDay> get days => groupOrdersByDay(filtered);

  TicketHistoryState copyWith({
    bool? isBusy,
    bool? failed,
    List<Order>? orders,
    OrderStatus? status,
    DateRangeFilter? date,
    String? typeKey,
    bool clearStatus = false,
    bool clearDate = false,
    bool clearType = false,
    DateTime? now,
  }) =>
      TicketHistoryState(
        isBusy: isBusy ?? this.isBusy,
        failed: failed ?? this.failed,
        orders: orders ?? this.orders,
        status: clearStatus ? null : (status ?? this.status),
        date: clearDate ? null : (date ?? this.date),
        typeKey: clearType ? null : (typeKey ?? this.typeKey),
        now: now ?? this.now,
      );
}

/// Histori Tiket (menu samping): seluruh pesanan tiket akun ini. Dibuka tanpa filter; setiap pemuatan
/// (dibuka / tarik ke bawah / pasang atau hapus filter) mengambil data terbaru dan menahan kerangka berkilau.
/// Keluar dari halaman membuang state ini, jadi filter selalu kosong saat dibuka lagi.
class TicketHistoryViewModel extends Notifier<TicketHistoryState> {
  bool _disposed = false;

  @override
  TicketHistoryState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    unawaited(_reload());
    // Riwayat dibuka: aktivitas baru dianggap sudah dilihat (titik merah "belum dibayar" tetap sampai dibayar)
    Future.microtask(() {
      final activity = ref.read(ticketActivityProvider.notifier);
      activity.markSeen();
      activity.refresh().ignore();
    });
    return TicketHistoryState(now: ref.read(clockProvider)());
  }

  Future<List<Order>?> _fetch() async {
    try {
      return await ref.read(ticketRepositoryProvider).getOrderHistory(ref.read(currentUserIdProvider));
    } on Exception {
      return null;
    }
  }

  Future<void> _reload() async {
    final result = _fetch();
    await Future.wait<Object?>([result, Future<void>.delayed(ref.read(ticketHistoryLoadingTimeProvider))]);
    final list = await result;
    if (_disposed) return;
    state = state.copyWith(isBusy: false, failed: list == null, orders: list ?? state.orders, now: ref.read(clockProvider)());
  }

  /// Tarik ke bawah.
  Future<void> refresh() async {
    state = state.copyWith(isBusy: true);
    await _reload();
  }

  Future<void> applyStatus(OrderStatus? status) async {
    state = state.copyWith(isBusy: true, status: status, clearStatus: status == null);
    await _reload();
  }

  Future<void> applyDate(DateRangeFilter? date) async {
    state = state.copyWith(isBusy: true, date: date, clearDate: date == null);
    await _reload();
  }

  Future<void> applyType(String? typeKey) async {
    state = state.copyWith(isBusy: true, typeKey: typeKey, clearType: typeKey == null);
    await _reload();
  }

  /// Tombol silang: semua filter dihapus.
  Future<void> clearFilters() async {
    state = state.copyWith(isBusy: true, clearStatus: true, clearDate: true, clearType: true);
    await _reload();
  }
}

final ticketHistoryViewModelProvider = NotifierProvider.autoDispose<TicketHistoryViewModel, TicketHistoryState>(TicketHistoryViewModel.new);
