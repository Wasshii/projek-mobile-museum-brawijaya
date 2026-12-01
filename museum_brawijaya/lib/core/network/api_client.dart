import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:museum_brawijaya/core/network/api_config.dart';

/// Error dari server / jaringan.
class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.message, this.code});

  /// Kode HTTP; 0 = tidak ada koneksi / waktu habis.
  final int statusCode;
  final String message;

  /// Kode dari backend, mis. "contact_taken", "code_invalid".
  final String? code;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// Klien HTTP sederhana untuk backend. Semua data source "Remote..." memakai ini.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Token akun yang masuk (dari register / login). Dikosongkan PresenceTracker setelah Log Out.
  String? authToken;

  /// Dipanggil bila server menolak sesi akun yang sedang masuk (token kedaluwarsa / akun sudah dihapus).
  void Function()? onUnauthorized;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  /// [timeout] opsional: batas waktu khusus (bawaan [ApiConfig.timeout]).
  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body, Duration? timeout}) =>
      _send('POST', path, body: body, timeout: timeout);

  /// Dipakai Verifikasi Dua Langkah (Profil > Keamanan). [timeout] opsional, sama seperti [post].
  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body, Duration? timeout}) =>
      _send('PUT', path, body: body, timeout: timeout);

  /// Melempar [ApiException] bila gagal.
  Future<Map<String, dynamic>> _send(String method, String path, {Map<String, dynamic>? body, Duration? timeout}) async {
    // Login / daftar (/auth/) bersifat publik: token akun yang sedang aktif TIDAK dikirim.
    // Kalau dikirim, salah password saat "Tambahkan Akun" akan dianggap sesi akun aktif ditolak.
    final token = path.contains('/auth/') ? null : authToken;
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$_baseUrl$path');

    final http.Response res;
    try {
      final request = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'DELETE' => _client.delete(uri, headers: headers),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body ?? <String, dynamic>{})),
        _ => _client.post(uri, headers: headers, body: jsonEncode(body ?? <String, dynamic>{})),
      };
      res = await request.timeout(timeout ?? ApiConfig.timeout);
    } on Exception {
      throw const ApiException(statusCode: 0, message: 'Tidak dapat terhubung ke server', code: 'network');
    }

    return _parse(res, token);
  }

  /// Multipart (form + file), default POST; [method] 'PUT' dipakai untuk mengubah ulasan beserta foto.
  /// Isi [filePaths] dikirim sebagai field [fileField] yang diulang untuk tiap file.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required List<String> filePaths,
    String method = 'POST',
  }) async {
    final token = authToken;
    final http.Response res;
    try {
      final request = http.MultipartRequest(method, Uri.parse('$_baseUrl$path'));
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.fields.addAll(fields);
      for (var i = 0; i < filePaths.length; i++) {
        // Dibaca sebagai bytes (bukan File) supaya juga jalan di web. Jenis file HARUS disebut jelas:
        // tanpa ini terkirim sebagai "application/octet-stream" dan backend menolaknya.
        final bytes = await XFile(filePaths[i]).readAsBytes();
        final type = _imageType(bytes);
        request.files.add(
          http.MultipartFile.fromBytes(fileField, bytes, filename: 'foto_$i.${type.subtype == 'jpeg' ? 'jpg' : type.subtype}', contentType: type),
        );
      }
      final streamed = await _client.send(request).timeout(ApiConfig.uploadTimeout);
      res = await http.Response.fromStream(streamed);
    } on Exception {
      throw const ApiException(statusCode: 0, message: 'Tidak dapat terhubung ke server', code: 'network');
    }
    return _parse(res, token);
  }

  /// Jenis gambar dari isi file (PNG / WEBP dikenali dari tanda awalnya; selain itu dianggap JPEG).
  static MediaType _imageType(List<int> b) {
    final png = b.length > 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47;
    if (png) return MediaType('image', 'png');
    final webp = b.length > 12 &&
        b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 && // "RIFF"
        b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50; // "WEBP"
    if (webp) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }

  /// Membaca respons JSON; melempar [ApiException] bila status bukan 2xx.
  /// [usedToken] = token yang dipakai permintaan ini (null bila permintaan publik).
  Map<String, dynamic> _parse(http.Response res, String? usedToken) {
    var json = <String, dynamic>{};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) json = decoded;
    } on FormatException {
      // Respons bukan JSON: dibiarkan kosong, status HTTP tetap dicek di bawah.
    }

    // Sesi ditolak server -> akun aktif keluar. Hanya bila token itu MASIH akun aktif: balasan
    // terlambat milik akun yang sudah ditinggalkan (ganti akun) tidak boleh mengeluarkan akun baru.
    if (usedToken != null &&
        usedToken == authToken &&
        (res.statusCode == 401 || (res.statusCode == 404 && json['code'] == 'account_missing'))) {
      onUnauthorized?.call();
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(
        statusCode: res.statusCode,
        message: (json['message'] as String?) ?? 'Terjadi kesalahan pada server',
        code: json['code'] as String?,
      );
    }
    return json;
  }
}



