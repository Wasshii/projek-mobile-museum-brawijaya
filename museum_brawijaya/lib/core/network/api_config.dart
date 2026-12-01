import 'package:flutter/foundation.dart' show kIsWeb;

/// Pengaturan koneksi ke backend (Express).
///
/// Alamat backend diatur saat menjalankan aplikasi:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000
///
/// Bila tidak diisi:
///   - Android emulator -> http://10.0.2.2:5000   (10.0.2.2 = komputer Anda)
///   - Chrome / web     -> http://localhost:5000
/// HP asli: wajib diisi dengan IP LAN komputer (satu Wi-Fi dengan HP).
class ApiConfig {
  ApiConfig._();

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    return kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';
  }

  /// true = pakai data dummy tanpa server:
  ///   flutter run --dart-define=USE_DUMMY=true
  static const bool useDummy = bool.fromEnvironment('USE_DUMMY');

  static const Duration timeout = Duration(seconds: 15);

  /// Jawaban chatbot AI (LLM + RAG) boleh lebih lama dari permintaan biasa.
  static const Duration chatTimeout = Duration(seconds: 40);

  /// Unggah foto ulasan boleh lebih lama (foto bisa besar, sinyal bisa lambat).
  static const Duration uploadTimeout = Duration(seconds: 60);
}
