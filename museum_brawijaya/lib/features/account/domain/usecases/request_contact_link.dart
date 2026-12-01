import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/contact_link_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/submit_contact.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';

/// ATURAN BISNIS menautkan kontak, langkah 1:
///  1. isi tidak kosong dan formatnya benar (nomor telepon 10-13 digit),
///  2. server memastikan kontak belum dipakai akun lain lalu mengirim kode verifikasi.
/// Mengembalikan [ContactSubmission] (berhasil membawa tujuan verifikasi, atau kunci teks error).
class RequestContactLink {
  RequestContactLink(this._repository);
  final ContactLinkRepository _repository;

  Future<ContactSubmission> call({
    required bool isPhone,
    required String email,
    required String phone,
    required Country country,
  }) async {
    final formatError = isPhone ? AuthValidators.linkPhoneError(phone) : AuthValidators.linkEmailError(email);
    if (formatError != null) return ContactSubmission.error(formatError);

    final cleanedPhone = AuthValidators.cleanPhone(phone);
    final contact = isPhone ? '${country.dial}$cleanedPhone' : email.trim().toLowerCase();

    try {
      await _repository.sendCode(isPhone: isPhone, contact: contact);
    } on ContactLinkException catch (e) {
      return ContactSubmission.error(e.errorKey);
    }
    return ContactSubmission.ok(contact: contact, cleanedPhone: cleanedPhone);
  }
}
