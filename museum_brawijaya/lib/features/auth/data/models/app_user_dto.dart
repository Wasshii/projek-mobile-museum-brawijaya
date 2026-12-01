import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';

/// DTO (Data Transfer Object) akun: bentuk data seperti yang dikirim / diterima web (JSON).
/// Konversi JSON dan DTO -> entity dilakukan DI SINI, supaya entity di domain tetap murni.
///
/// TODO(integrasi): sesuaikan nama field JSON dengan respons API web yang sudah jadi.
class AppUserDto {
  const AppUserDto({required this.id, required this.name, this.email, this.phone, this.twoStep = false});

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final bool twoStep;

  factory AppUserDto.fromJson(Map<String, dynamic> json) => AppUserDto(
        id: json['id'].toString(), // server mengirim angka; di aplikasi tetap String
        name: json['name'] as String,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        twoStep: json['two_step'] == true,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'phone': phone, 'two_step': twoStep};

  AppUser toEntity() => AppUser(id: id, name: name, email: email, phone: phone, twoStep: twoStep);
}
