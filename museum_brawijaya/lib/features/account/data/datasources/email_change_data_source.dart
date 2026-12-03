/// Sumber data ganti email penautan (hanya versi server; tidak ada versi dummy karena kodenya dikirim lewat Brevo).
abstract class EmailChangeDataSource {
  Future<void> sendOldCode();
  Future<String> verifyOldCode(String code);
  Future<void> sendNewCode({required String changeToken, required String newEmail});
  Future<String> verifyNewCode({required String changeToken, required String newEmail, required String code});
  Future<String> confirm(String confirmToken);
}
