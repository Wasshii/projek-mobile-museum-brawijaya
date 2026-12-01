import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

/// DTO pesanan tiket: bentuk data seperti di web (JSON, tanggal berupa teks ISO-8601,
/// cara bayar berupa teks "cash" / "qr").
///
/// TODO(integrasi): sesuaikan nama field JSON dengan respons API web.
class OrderDto {
  const OrderDto({
    required this.userId,
    required this.typeKey,
    required this.count,
    required this.pay,
    required this.total,
    required this.name,
    required this.createdAt,
    required this.accessCode,
    required this.transactionId,
    this.status = 'paid',
    this.accessExpiresAt,
  });

  final String userId;
  final String typeKey;
  final int count;
  final String pay; // "cash" | "qr"
  final int total;
  final String name;
  final String createdAt; // ISO-8601
  final String accessCode;
  final String transactionId;
  final String status; // "pending" | "paid" | "failed"
  final String? accessExpiresAt; // ISO-8601 dari server

  factory OrderDto.fromJson(Map<String, dynamic> json) => OrderDto(
        userId: json['user_id'] as String,
        typeKey: json['type_key'] as String,
        count: (json['count'] as num).toInt(),
        pay: json['pay'] as String,
        total: (json['total'] as num).toInt(),
        name: json['name'] as String,
        createdAt: json['created_at'] as String,
        accessCode: json['access_code'] as String,
        transactionId: json['transaction_id'] as String,
        status: (json['status'] as String?) ?? 'paid',
        accessExpiresAt: json['access_expires_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'type_key': typeKey,
        'count': count,
        'pay': pay,
        'total': total,
        'name': name,
        'created_at': createdAt,
        'access_code': accessCode,
        'transaction_id': transactionId,
        if (status != 'paid') 'status': status,
        if (accessExpiresAt != null) 'access_expires_at': accessExpiresAt,
      };

  factory OrderDto.fromEntity(Order o) => OrderDto(
        userId: o.userId,
        typeKey: o.typeKey,
        count: o.count,
        pay: o.pay.name,
        total: o.total,
        name: o.name,
        createdAt: o.createdAt.toIso8601String(),
        accessCode: o.accessCode,
        transactionId: o.transactionId,
        status: o.status.name,
        accessExpiresAt: o.accessExpiresAt?.toIso8601String(),
      );

  Order toEntity() => Order(
        userId: userId,
        typeKey: typeKey,
        count: count,
        pay: PayType.values.byName(pay),
        total: total,
        name: name,
        createdAt: DateTime.parse(createdAt).toLocal(),
        accessCode: accessCode,
        transactionId: transactionId,
        status: OrderStatus.values.byName(status),
        accessExpiresAt: accessExpiresAt == null ? null : DateTime.parse(accessExpiresAt!).toLocal(),
      );
}
