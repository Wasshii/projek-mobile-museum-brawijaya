/// Daftar negara untuk kode telepon. Tambah negara baru cukup tambah satu baris
/// di sini + teks nama negaranya di core/l10n/app_strings.dart.
class Country {
  const Country(this.iso, this.dial, this.nameKey);
  final String iso; // tampil di form: "ID"
  final String dial; // kode telepon: "+62"
  final String nameKey; // kunci terjemahan nama negara
}

const List<Country> kCountries = [
  Country('ID', '+62', 'country_id'),
  Country('US', '+1', 'country_us'),
];
