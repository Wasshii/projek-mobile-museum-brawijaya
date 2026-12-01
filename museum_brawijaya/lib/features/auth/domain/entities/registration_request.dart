import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';

/// Data yang dikirim ke server saat akun dibuat.
class RegistrationRequest {
  const RegistrationRequest({
    required this.name,
    required this.isPhone,
    required this.email,
    required this.country,
    required this.phone,
    required this.password,
  });

  final String name;
  final bool isPhone;
  final String email;
  final Country country;

  /// Angka saja, tanpa 0 di depan & tanpa kode negara.
  final String phone;
  final String password;

  /// Alamat tujuan verifikasi: email, atau nomor lengkap dengan kode negara.
  String get contact => isPhone ? '${country.dial}$phone' : email;
}
