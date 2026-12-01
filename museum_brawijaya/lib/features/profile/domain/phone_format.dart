import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';

/// Nomor lengkap dari server ("+6281271625513") -> tampilan rapi: "+62 0812-7162-5513".
/// Indonesia (+62) memakai 0 di depan dan kelompok 4 angka; negara lain kelompok 3 angka.
String formatPhone(String full) {
  Country? country;
  for (final c in kCountries) {
    if (full.startsWith(c.dial) && (country == null || c.dial.length > country.dial.length)) country = c;
  }
  if (country == null) return full;

  final national = full.substring(country.dial.length);
  final isId = country.iso == 'ID';
  final digits = isId ? '0$national' : national;
  final size = isId ? 4 : 3;

  final groups = <String>[];
  for (var i = 0; i < digits.length; i += size) {
    final end = i + size;
    groups.add(digits.substring(i, end > digits.length ? digits.length : end));
  }
  // kelompok terakhir yang terlalu pendek digabung ke kelompok sebelumnya
  if (groups.length > 1 && groups.last.length < 3) {
    final last = groups.removeLast();
    groups[groups.length - 1] = '${groups.last}$last';
  }
  return '${country.dial} ${groups.join('-')}';
}
