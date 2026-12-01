/// Melaporkan status Online / Offline akun ke server.
abstract class PresenceDataSource {
  /// "Saya masih memakai aplikasi" (dipanggil berkala).
  Future<void> heartbeat();

  /// "Saya berhenti" (Log Out / aplikasi ke latar belakang).
  Future<void> goOffline();
}
