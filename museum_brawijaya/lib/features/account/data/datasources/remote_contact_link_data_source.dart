import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/account/data/datasources/contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';

/// Sumber data yang memanggil backend (`/api/mobile/account/contact/...`).
/// Kontak yang tertaut langsung tersimpan di tabel pengunjung, jadi ikut tampil di Data User (web admin).
class RemoteContactLinkDataSource implements ContactLinkDataSource {
  RemoteContactLinkDataSource(this._api);
  final ApiClient _api;

  String _type(bool isPhone) => isPhone ? 'phone' : 'email';

  /// Kode error backend -> kunci teks aplikasi. Kode yang tidak dikenal dilempar ulang.
  ContactLinkException? _map(ApiException e, bool isPhone) {
    switch (e.code) {
      case 'contact_taken':
        return ContactLinkException(isPhone ? 'phone_taken' : 'email_taken');
      case 'already_linked':
        return const ContactLinkException('link_already');
      case 'code_invalid':
        return const ContactLinkException('link_code_invalid');
      case 'code_expired':
        return const ContactLinkException('link_code_expired');
    }
    return null;
  }

  @override
  Future<void> sendCode({required bool isPhone, required String contact}) async {
    try {
      await _api.post('/api/mobile/account/contact/send-code', body: {'contact_type': _type(isPhone), 'contact': contact});
    } on ApiException catch (e) {
      final mapped = _map(e, isPhone);
      if (mapped != null) throw mapped;
      rethrow;
    }
  }

  @override
  Future<String> confirm({required bool isPhone, required String contact, required String code}) async {
    try {
      final res = await _api.post(
        '/api/mobile/account/contact/verify',
        body: {'contact_type': _type(isPhone), 'contact': contact, 'code': code},
      );
      final user = res['user'] as Map<String, dynamic>;
      return (isPhone ? user['phone'] : user['email']) as String? ?? contact;
    } on ApiException catch (e) {
      final mapped = _map(e, isPhone);
      if (mapped != null) throw mapped;
      rethrow;
    }
  }
}
