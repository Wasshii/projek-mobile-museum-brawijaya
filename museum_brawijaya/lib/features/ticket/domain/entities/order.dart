/// Cara pembayaran.
enum PayType { cash, qr }

/// Status pesanan: menunggu pembayaran, sudah dibayar, gagal, atau dibatalkan pengguna.
enum OrderStatus { pending, paid, failed, cancelled }

/// Satu pesanan tiket. Dibuat oleh [TicketRepository.createOrder];
/// nanti kode akses & ID transaksi berasal dari server.
class Order {
  const Order({
    required this.userId,
    required this.typeKey,
    required this.count,
    required this.pay,
    required this.total,
    required this.name,
    required this.createdAt,
    required this.accessCode,
    required this.transactionId,
    this.status = OrderStatus.paid,
    this.accessExpiresAt,
  });

  final String userId; // pemilik pesanan
  final String typeKey; // kunci terjemahan jenis tiket
  final int count;
  final PayType pay;
  final int total;
  final String name; // nama pemesan
  final DateTime createdAt;
  final String accessCode; // huruf besar + kecil + angka
  final String transactionId; // angka saja (juga isi QR)
  final OrderStatus status;

  /// Batas berlaku kode akses dari server. null = sampai pukul 23.59 hari pemesanan.
  final DateTime? accessExpiresAt;

  /// Berapa HARI KALENDER yang lalu pesanan ini dibuat (0 = hari ini). Tidak pernah negatif.
  int daysAgo(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final day = DateTime.utc(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(day).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Kode akses masih berlaku pada waktu [now]: belum lewat pukul 23.59 hari pemesanan
  /// (atau batas dari server, bila ada). Halaman yang memakainya hanya menerima pesanan
  /// yang sudah dibayar (setelah pembayaran / dari Riwayat Tiket).
  bool isAccessActiveAt(DateTime now) {
    if (status == OrderStatus.cancelled) return false; // pesanan dibatalkan: kode akses tidak berlaku
    final limit = accessExpiresAt ?? DateTime(createdAt.year, createdAt.month, createdAt.day + 1);
    return now.isBefore(limit);
  }

  /// Dua pesanan dianggap sama bila ID transaksinya sama.
  @override
  bool operator ==(Object other) => other is Order && other.transactionId == transactionId;

  @override
  int get hashCode => transactionId.hashCode;
}
