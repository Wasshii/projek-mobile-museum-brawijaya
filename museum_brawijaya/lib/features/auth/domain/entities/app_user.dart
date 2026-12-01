/// Id yang dipakai bila belum ada akun yang masuk.
const String kGuestUserId = 'guest';

/// Akun yang sedang dipakai di aplikasi.
///
/// [id] adalah kunci unik akun (BUKAN nama, karena nama bisa kembar).
/// Nanti [id] berasal dari server.
class AppUser {
  const AppUser({required this.id, required this.name, this.email, this.phone, this.twoStep = false});

  final String id;
  final String name;
  final String? email;

  /// Nomor lengkap dengan kode negara, mis. "+6281234567890".
  final String? phone;

  /// Verifikasi Dua Langkah hidup: login (email + password) juga butuh kode dari email.
  final bool twoStep;

  /// Salinan dengan email / nomor telepon yang baru ditautkan, atau status Verifikasi Dua Langkah yang baru.
  AppUser copyWith({String? email, String? phone, bool? twoStep}) =>
      AppUser(id: id, name: name, email: email ?? this.email, phone: phone ?? this.phone, twoStep: twoStep ?? this.twoStep);
}
