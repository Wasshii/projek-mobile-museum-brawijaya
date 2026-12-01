import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// Penanda titik merah di menu samping dan "Ticket History".
class TicketActivityState {
  const TicketActivityState({this.hasPending = false, this.unseen = false});

  /// Ada pesanan yang belum dibayar (pembayarannya belum dilanjutkan).
  final bool hasPending;

  /// Ada aktivitas baru (beli tiket / batalkan pembayaran) yang belum dilihat di Riwayat Tiket.
  final bool unseen;

  /// Titik merah tampil bila salah satunya benar; hilang bila tidak ada aktivitas sama sekali.
  bool get showDot => hasPending || unseen;

  TicketActivityState copyWith({bool? hasPending, bool? unseen}) =>
      TicketActivityState(hasPending: hasPending ?? this.hasPending, unseen: unseen ?? this.unseen);
}

/// Titik merah aktivitas tiket milik akun aktif.
///  - muncul saat user membeli tiket, membatalkan pembayaran, atau meninggalkan pesanan yang belum dibayar;
///  - "belum dibayar" dibaca dari server, jadi tetap ada setelah aplikasi dibuka ulang;
///  - "aktivitas baru" hilang begitu user membuka Riwayat Tiket ([markSeen]).
/// Ganti akun otomatis memuat ulang penandanya (per akun).
class TicketActivityViewModel extends Notifier<TicketActivityState> {
  final Set<String> _unseenUsers = {}; // akun yang punya aktivitas belum dilihat
  int _generation = 0; // naik setiap akun aktif berganti: hasil muat milik akun lama dibuang

  @override
  TicketActivityState build() {
    final userId = ref.watch(currentUserIdProvider);
    final generation = ++_generation;
    unawaited(_loadPending(userId, generation));
    return TicketActivityState(unseen: _unseenUsers.contains(userId));
  }

  Future<void> _loadPending(String userId, int generation) async {
    if (userId == kGuestUserId) return;
    var pending = false;
    try {
      final orders = await ref.read(ticketRepositoryProvider).getOrderHistory(userId);
      pending = orders.any((o) => o.status == OrderStatus.pending);
    } on Exception {
      return; // gagal sesaat: penanda lama dipertahankan
    }
    if (generation != _generation) return; // akun sudah berganti
    state = state.copyWith(hasPending: pending);
  }

  /// Muat ulang status "belum dibayar" dari server (setelah beli / bayar / batal).
  Future<void> refresh() => _loadPending(ref.read(currentUserIdProvider), _generation);

  /// Aktivitas baru: beli tiket atau batalkan pembayaran.
  void markUnseen() {
    _unseenUsers.add(ref.read(currentUserIdProvider));
    state = state.copyWith(unseen: true);
  }

  /// Pengguna membuka Riwayat Tiket: aktivitas baru dianggap sudah dilihat.
  void markSeen() {
    _unseenUsers.remove(ref.read(currentUserIdProvider));
    state = state.copyWith(unseen: false);
  }
}

final ticketActivityProvider = NotifierProvider<TicketActivityViewModel, TicketActivityState>(TicketActivityViewModel.new);
