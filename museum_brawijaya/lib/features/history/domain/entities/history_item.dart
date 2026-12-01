/// Kategori benda sejarah. Teks tombol diambil dari core/l10n/app_strings.dart ([labelKey]).
/// [serverLabel] = nilai kolom "jenis" yang diisi admin di web (menu Koleksi Sejarah).
enum HistoryCategory {
  currency('cat_currency', 'Mata Uang'),
  weapon('cat_weapon', 'Senjata'),
  vehicle('cat_vehicle', 'Kendaraan'),
  uniform('cat_uniform', 'Seragam'),
  map('cat_map', 'Peta'),
  instrument('cat_instrument', 'Alat Musik'),
  statue('cat_statue', 'Patung'),
  event('cat_event', 'Peristiwa');

  const HistoryCategory(this.labelKey, this.serverLabel);

  /// Kunci terjemahan (lihat core/l10n/app_strings.dart)
  final String labelKey;

  /// Nilai yang dikirim server, mis. "Alat Musik".
  final String serverLabel;

  /// Membaca teks kategori dari server (atau nama enum). Tidak dikenal -> null:
  /// bendanya tetap tampil di tombol "Semua", hanya tidak masuk tombol kategori mana pun.
  static HistoryCategory? parse(String raw) {
    final key = raw.trim().toLowerCase();
    for (final c in values) {
      if (c.name == key || c.serverLabel.toLowerCase() == key) return c;
    }
    return null;
  }
}

/// Folder foto contoh (data dummy). Foto dari server berupa URL / path "/uploads/koleksi/...".
const String kHistoryImageDir = 'assets/images/history/';

class HistoryItem {
  const HistoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.year,
    required this.image,
    this.categoryLabel,
    this.story = '',
    this.identity = '',
  });

  final String id; // harus unik (dipakai untuk tombol simpan)
  final String name;

  /// Kategori untuk tombol penyaring; null bila teks dari server tidak dikenal.
  final HistoryCategory? category;

  /// Teks kategori apa adanya dari server (ditampilkan bila [category] null).
  final String? categoryLabel;

  /// Tahun benda; null bila admin tidak mengisinya.
  final int? year;

  /// Foto: nama file di assets/images/history/ (dummy), URL penuh, atau path server ("/uploads/koleksi/xx.jpg").
  final String image;

  /// Sejarah benda (tab "Cerita").
  final String story;

  /// Keterangan identitas benda (tab "Identitas").
  final String identity;
}
