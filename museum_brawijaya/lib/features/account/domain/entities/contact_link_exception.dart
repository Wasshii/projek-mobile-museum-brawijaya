/// Penolakan dari aturan penautan email / nomor telepon (bukan masalah jaringan).
/// [errorKey] = kunci teks error di core/l10n/app_strings.dart.
class ContactLinkException implements Exception {
  const ContactLinkException(this.errorKey);
  final String errorKey;

  @override
  String toString() => 'ContactLinkException($errorKey)';
}
