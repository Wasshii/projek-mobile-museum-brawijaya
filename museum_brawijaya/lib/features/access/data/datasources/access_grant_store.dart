import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Tempat menyimpan "akun ini sudah memasukkan kode akses yang benar, berlaku sampai ...".
/// Satu HP boleh punya beberapa akun, jadi disimpan per id akun.
abstract class AccessGrantStore {
  Future<Map<String, DateTime>> load();
  Future<void> save(Map<String, DateTime> grants);
}

/// Disimpan terenkripsi (Keystore / Keychain). Semua kegagalan ditangkap: penyimpanan tidak boleh
/// membuat aplikasi berhenti (paling buruk pengguna diminta memasukkan kode lagi).
class SecureAccessGrantStore implements AccessGrantStore {
  SecureAccessGrantStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'museum_access_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<Map<String, DateTime>> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return {};
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in map.entries) e.key: DateTime.parse(e.value as String)};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> save(Map<String, DateTime> grants) async {
    try {
      await _storage.write(key: _key, value: jsonEncode({for (final e in grants.entries) e.key: e.value.toIso8601String()}));
    } catch (_) {
      // diabaikan
    }
  }
}

/// Hanya di memori (mode dummy / tes).
class MemoryAccessGrantStore implements AccessGrantStore {
  Map<String, DateTime> _grants = {};

  @override
  Future<Map<String, DateTime>> load() async => Map.of(_grants);

  @override
  Future<void> save(Map<String, DateTime> grants) async => _grants = Map.of(grants);
}
