import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';

/// DTO permintaan pendaftaran (isi body `POST /auth/register`).
///
/// TODO(integrasi): sesuaikan nama field JSON dengan API web.
class RegistrationRequestDto {
  const RegistrationRequestDto({
    required this.name,
    required this.isPhone,
    required this.contact,
    required this.password,
  });

  final String name;
  final bool isPhone;

  /// Email, atau nomor lengkap dengan kode negara.
  final String contact;
  final String password;

  factory RegistrationRequestDto.fromEntity(RegistrationRequest r) =>
      RegistrationRequestDto(name: r.name, isPhone: r.isPhone, contact: r.contact, password: r.password);

  Map<String, dynamic> toJson() => {
        'name': name,
        'contact_type': isPhone ? 'phone' : 'email',
        'contact': contact,
        'password': password,
      };
}
