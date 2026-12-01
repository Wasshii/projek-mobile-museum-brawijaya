import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';

/// Sesi login satu akun yang tersimpan di HP: token + data akun.
class StoredSession {
  const StoredSession({required this.token, required this.user});
  final String token;
  final AppUser user;
}

/// Semua akun yang pernah masuk di HP ini (maksimal satu yang aktif).
///
/// Objek ini TIDAK berubah (immutable): setiap perubahan menghasilkan objek baru,
/// jadi mudah diuji. Yang menyimpannya ke HP adalah [SessionStore].
class SessionBook {
  const SessionBook({this.accounts = const [], this.activeId, this.onboarded = false});

  /// Belum ada akun tersimpan.
  static const SessionBook empty = SessionBook();

  /// Urutan = urutan akun ditambahkan.
  final List<StoredSession> accounts;

  /// Id akun yang sedang dipakai; null = tidak ada yang aktif (mis. setelah Log Out).
  final String? activeId;

  /// true bila pengguna sudah pernah masuk / daftar di HP ini. Setelah itu aplikasi tidak
  /// menampilkan lagi pengantar (Welcome + Pilih Bahasa) dan langsung ke pilihan Login / Sign Up.
  final bool onboarded;

  StoredSession? byId(String id) {
    for (final s in accounts) {
      if (s.user.id == id) return s;
    }
    return null;
  }

  StoredSession? get active => activeId == null ? null : byId(activeId!);

  /// Menambah akun (atau memperbarui bila id-nya sudah ada) dan menjadikannya aktif.
  SessionBook withAccount(StoredSession session) {
    final list = [...accounts];
    final i = list.indexWhere((s) => s.user.id == session.user.id);
    if (i >= 0) {
      list[i] = session;
    } else {
      list.add(session);
    }
    return SessionBook(accounts: list, activeId: session.user.id, onboarded: true);
  }

  SessionBook withActive(String id) =>
      byId(id) == null ? this : SessionBook(accounts: accounts, activeId: id, onboarded: onboarded);

  /// Membuang satu akun dari HP (Log Out / akun dihapus). Akun lain tetap tersimpan.
  SessionBook without(String id) => SessionBook(
        accounts: accounts.where((s) => s.user.id != id).toList(),
        activeId: activeId == id ? null : activeId,
        onboarded: onboarded,
      );
}

/// Tempat menyimpan [SessionBook] supaya akun TETAP MASUK setelah aplikasi ditutup.
abstract class SessionStore {
  Future<SessionBook> load();
  Future<void> save(SessionBook book);
}

/// Disimpan terenkripsi (Android Keystore / iOS Keychain). Gagal membaca -> dianggap belum masuk.
/// Semua kegagalan (termasuk Error seperti "binding belum siap" saat unit test tanpa platform)
/// ditangkap: penyimpanan tidak boleh membuat aplikasi / tes berhenti.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'museum_sessions_v2';
  static const String _oldKey = 'museum_session_v1'; // versi lama: hanya satu akun

  final FlutterSecureStorage _storage;

  @override
  Future<SessionBook> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw != null) return _decode(raw);

      // Pemakai versi lama: pindahkan satu akun tersimpan itu ke format baru.
      final old = await _storage.read(key: _oldKey);
      if (old != null) {
        final session = _session(jsonDecode(old) as Map<String, dynamic>);
        return const SessionBook().withAccount(session);
      }
      return SessionBook.empty;
    } catch (_) {
      await _wipe(); // data rusak / kunci enkripsi hilang (mis. setelah pasang ulang)
      return SessionBook.empty;
    }
  }

  @override
  Future<void> save(SessionBook book) async {
    try {
      await _storage.write(key: _key, value: _encode(book));
      await _storage.delete(key: _oldKey);
    } catch (_) {
      // Gagal menyimpan: aplikasi tetap jalan, hanya perlu login lagi setelah ditutup.
    }
  }

  Future<void> _wipe() async {
    try {
      await _storage.delete(key: _key);
      await _storage.delete(key: _oldKey);
    } catch (_) {
      // diabaikan
    }
  }

  static String _encode(SessionBook b) => jsonEncode({
        'onboarded': b.onboarded,
        'active': b.activeId,
        'accounts': [
          for (final s in b.accounts)
            {
              'token': s.token,
              'id': s.user.id,
              'name': s.user.name,
              'email': s.user.email,
              'phone': s.user.phone,
              'twoStep': s.user.twoStep,
            },
        ],
      });

  static SessionBook _decode(String raw) {
    final m = jsonDecode(raw) as Map<String, dynamic>;
    final accounts = [
      for (final a in (m['accounts'] as List<dynamic>? ?? const []))
        _session(a as Map<String, dynamic>),
    ];
    final active = m['active'] as String?;
    return SessionBook(
      accounts: accounts,
      activeId: accounts.any((s) => s.user.id == active) ? active : null,
      onboarded: m['onboarded'] == true || accounts.isNotEmpty,
    );
  }

  static StoredSession _session(Map<String, dynamic> m) => StoredSession(
        token: m['token'] as String,
        user: AppUser(
          id: m['id'] as String,
          name: m['name'] as String,
          email: m['email'] as String?,
          phone: m['phone'] as String?,
          twoStep: m['twoStep'] == true,
        ),
      );
}

/// Mode dummy / tes: hanya di memori.
class MemorySessionStore implements SessionStore {
  SessionBook _book = SessionBook.empty;

  @override
  Future<SessionBook> load() async => _book;

  @override
  Future<void> save(SessionBook book) async => _book = book;
}
