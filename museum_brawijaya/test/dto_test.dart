// Lapisan DATA: DTO (JSON <-> objek <-> entity).
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_brawijaya/features/auth/data/models/app_user_dto.dart';
import 'package:museum_brawijaya/features/auth/data/models/registration_request_dto.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/history/data/models/history_item_dto.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/ticket/data/models/order_dto.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';

void main() {
  group('HistoryItemDto', () {
    const json = {
      'id': 'veh_01',
      'name': 'Mobil De Soto',
      'category': 'vehicle',
      'year': 1948,
      'image': 'x.jpg',
      'story': 'Cerita',
      'identity': 'Identitas',
    };

    test('fromJson -> toEntity', () {
      final entity = HistoryItemDto.fromJson(json).toEntity();
      expect(entity.id, 'veh_01');
      expect(entity.category, HistoryCategory.vehicle);
      expect(entity.year, 1948);
      expect(entity.image, 'x.jpg');
      expect(entity.story, 'Cerita');
      expect(entity.identity, 'Identitas');
    });

    test('toJson mengembalikan bentuk semula', () {
      expect(HistoryItemDto.fromJson(json).toJson(), json);
    });

    test('kategori dari web (teks) dikenali; yang tidak dikenal -> null tetapi tetap tampil', () {
      expect(HistoryItemDto.fromJson({...json, 'category': 'Alat Musik'}).toEntity().category, HistoryCategory.instrument);
      final unknown = HistoryItemDto.fromJson({...json, 'category': 'tidak_ada'}).toEntity();
      expect(unknown.category, isNull);
      expect(unknown.categoryLabel, 'tidak_ada');
    });

    test('tahun boleh kosong', () {
      expect(HistoryItemDto.fromJson({...json, 'year': null}).toEntity().year, isNull);
    });
  });

  group('OrderDto', () {
    test('entity -> DTO -> JSON -> DTO -> entity tidak berubah', () {
      final order = Order(
        userId: 'u1',
        typeKey: 'booking_title',
        count: 2,
        pay: PayType.qr,
        total: 20000,
        name: 'Budi Santoso',
        createdAt: DateTime(2026, 11, 12, 9, 30),
        accessCode: 'Ab3dEf7hJk',
        transactionId: '123456789012345678',
      );
      final back = OrderDto.fromJson(OrderDto.fromEntity(order).toJson()).toEntity();
      expect(back.userId, order.userId);
      expect(back.pay, PayType.qr);
      expect(back.total, 20000);
      expect(back.createdAt, order.createdAt);
      expect(back.accessCode, order.accessCode);
      expect(back.transactionId, order.transactionId);
    });
  });

  group('AppUserDto & RegistrationRequestDto', () {
    test('AppUserDto fromJson -> toEntity', () {
      final user = AppUserDto.fromJson({'id': 'usr_1', 'name': 'Budi', 'email': 'a@gmail.com', 'phone': null}).toEntity();
      expect(user.id, 'usr_1');
      expect(user.email, 'a@gmail.com');
      expect(user.phone, isNull);
    });

    test('RegistrationRequestDto.toJson memakai contact_type', () {
      final dto = RegistrationRequestDto.fromEntity(RegistrationRequest(
        name: 'Budi Santoso',
        isPhone: true,
        email: '',
        country: kCountries.first,
        phone: '81234567890',
        password: 'Abcdef123!',
      ));
      expect(dto.toJson()['contact_type'], 'phone');
      expect(dto.toJson()['contact'], '+6281234567890');
    });
  });
}
