import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/access/data/datasources/access_data_source.dart';

/// Kode akses diperiksa SERVER: tiket sudah dibayar, belum lewat 23:59, dan milik akun ini
/// (atau kode dari loket yang diberikan admin).
class RemoteAccessDataSource implements AccessDataSource {
  RemoteAccessDataSource(this._api);
  final ApiClient _api;

  @override
  Future<bool> verifyAccessCode({required String userId, required String code}) async {
    try {
      final res = await _api.post('/api/mobile/access/verify', body: {'code': code.trim()});
      return res['valid'] == true;
    } on ApiException catch (e) {
      if (e.statusCode == 400) return false; // format kode tidak sah
      rethrow;
    }
  }
}
