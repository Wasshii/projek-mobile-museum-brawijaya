import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';

/// Hasil [SubmitContact]: berhasil (membawa tujuan verifikasi) atau gagal (kunci teks error).
class ContactSubmission {
  const ContactSubmission.ok({required this.contact, required this.cleanedPhone}) : errorKey = null;
  const ContactSubmission.error(String key)
      : errorKey = key,
        contact = '',
        cleanedPhone = '';

  final String? errorKey;

  /// Email (huruf kecil) atau nomor lengkap dengan kode negara.
  final String contact;

  /// Nomor tanpa 0 di depan & tanpa kode negara.
  final String cleanedPhone;

  bool get isOk => errorKey == null;
}

/// ATURAN BISNIS pendaftaran langkah 2:
///  1. format email / telepon benar,
///  2. belum terdaftar (mencegah duplikat),
///  3. minta server mengirim kode verifikasi.
class SubmitContact {
  SubmitContact(this._repository);
  final AuthRepository _repository;

  Future<ContactSubmission> call({
    required bool isPhone,
    required String email,
    required String phone,
    required Country country,
  }) async {
    final formatError = AuthValidators.contactFormatError(isPhone: isPhone, email: email, phone: phone);
    if (formatError != null) return ContactSubmission.error(formatError);

    final cleanedPhone = AuthValidators.cleanPhone(phone);
    final contact = isPhone ? '${country.dial}$cleanedPhone' : email.trim().toLowerCase();

    final taken = await _repository.isContactRegistered(isPhone: isPhone, contact: contact);
    if (taken) return ContactSubmission.error(isPhone ? 'phone_taken' : 'email_taken');

    await _repository.sendVerificationCode(isPhone: isPhone, contact: contact);
    return ContactSubmission.ok(contact: contact, cleanedPhone: cleanedPhone);
  }
}
