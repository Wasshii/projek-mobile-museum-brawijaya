import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/account/data/datasources/email_change_data_source.dart';
import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';

/// Memanggil backend (`/api/mobile/account/email/change/...`). Kode verifikasi dikirim server lewat Brevo.
class RemoteEmailChangeDataSource implements EmailChangeDataSource {
  RemoteEmailChangeDataSource(this._api);
  final ApiClient _api;

  static const String _base = '/api/mobile/account/email/change';

  /// Kode error backend -> kunci teks aplikasi. Kode yang tidak dikenal dilempar ulang (jaringan / server).
  ContactLinkException? _map(ApiException e) {
    switch (e.code) {
      case 'code_invalid':
        return const ContactLinkException('link_code_invalid');
      case 'code_expired':
        return const ContactLinkException('link_code_expired');
      case 'email_same':
        return const ContactLinkException('chg_email_same');
      case 'contact_taken':
        return const ContactLinkException('email_taken');
      case 'change_expired':
        return const ContactLinkException('forgot_reset_expired');
      case 'email_unavailable':
        return const ContactLinkException('mail_unavailable');
      case 'rate_limited':
        return const ContactLinkException('mail_rate_limited');
    }
    return null;
  }

  Future<Map<String, dynamic>> _post(String step, [Map<String, dynamic>? body]) async {
    try {
      return await _api.post('$_base/$step', body: body);
    } on ApiException catch (e) {
      final mapped = _map(e);
      if (mapped != null) throw mapped;
      rethrow;
    }
  }

  @override
  Future<void> sendOldCode() async {
    await _post('send-old');
  }

  @override
  Future<String> verifyOldCode(String code) async {
    final res = await _post('verify-old', {'code': code});
    return res['change_token'] as String;
  }

  @override
  Future<void> sendNewCode({required String changeToken, required String newEmail}) async {
    await _post('send-new', {'change_token': changeToken, 'new_email': newEmail});
  }

  @override
  Future<String> verifyNewCode({required String changeToken, required String newEmail, required String code}) async {
    final res = await _post('verify-new', {'change_token': changeToken, 'new_email': newEmail, 'code': code});
    return res['confirm_token'] as String;
  }

  @override
  Future<String> confirm(String confirmToken) async {
    final res = await _post('confirm', {'confirm_token': confirmToken});
    final user = res['user'] as Map<String, dynamic>;
    return user['email'] as String;
  }
}
