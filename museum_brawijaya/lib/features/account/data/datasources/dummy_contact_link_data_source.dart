import 'package:museum_brawijaya/features/account/data/datasources/contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';

/// Data contoh KHUSUS unit test (di-override pada provider). Aplikasi sungguhan tidak memakainya:
/// kode penautan yang benar hanya berasal dari terminal backend.
class DummyContactLinkDataSource implements ContactLinkDataSource {
  /// Kode yang dianggap benar.
  static const String validCode = '111111';

  /// Kode yang dianggap sudah kedaluwarsa (mis. kode lama setelah "Kirim ulang").
  static const String expiredCode = '000000';

  /// Kontak yang dianggap sudah dipakai akun lain.
  static const Set<String> takenContacts = {'+6281234567890', 'admin01@gmail.com'};

  @override
  Future<void> sendCode({required bool isPhone, required String contact}) async {
    if (takenContacts.contains(contact)) throw ContactLinkException(isPhone ? 'phone_taken' : 'email_taken');
  }

  @override
  Future<String> confirm({required bool isPhone, required String contact, required String code}) async {
    if (code == expiredCode) throw const ContactLinkException('link_code_expired');
    if (code != validCode) throw const ContactLinkException('link_code_invalid');
    return contact;
  }
}
