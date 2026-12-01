import 'package:museum_brawijaya/features/account/domain/entities/account_security.dart';

/// KONTRAK keamanan akun: status Verifikasi Dua Langkah. Kegagalan dilempar sebagai `ApiException`
/// (kode email_required bila menghidupkannya tanpa email tertaut).
abstract class AccountSecurityRepository {
  Future<AccountSecurity> getSecurity();

  /// Menghidupkan / mematikan Verifikasi Dua Langkah. Mengembalikan status terbaru di server.
  Future<bool> setTwoStep(bool enabled);
}
