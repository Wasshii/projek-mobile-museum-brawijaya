import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/contact_link_repository.dart';

/// Hasil [ConfirmContactLink]: kontak yang tersimpan di akun, atau kunci teks error.
class ContactLinkResult {
  const ContactLinkResult.ok(String this.contact) : errorKey = null;
  const ContactLinkResult.error(String this.errorKey) : contact = null;

  final String? contact;
  final String? errorKey;
  bool get isOk => errorKey == null;
}

/// ATURAN BISNIS menautkan kontak, langkah 2: kode tidak boleh kosong, lalu server memeriksanya
/// (salah -> "tidak valid"; kode lama yang sudah digantikan kode baru -> "kedaluwarsa").
class ConfirmContactLink {
  ConfirmContactLink(this._repository);
  final ContactLinkRepository _repository;

  Future<ContactLinkResult> call({required bool isPhone, required String contact, required String code}) async {
    if (code.trim().isEmpty) return const ContactLinkResult.error('link_code_empty');
    try {
      final saved = await _repository.confirm(isPhone: isPhone, contact: contact, code: code.trim());
      return ContactLinkResult.ok(saved);
    } on ContactLinkException catch (e) {
      return ContactLinkResult.error(e.errorKey);
    }
  }
}
