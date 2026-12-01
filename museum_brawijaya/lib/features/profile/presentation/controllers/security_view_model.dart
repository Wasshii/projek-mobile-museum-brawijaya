import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Verifikasi Dua Langkah (Profil > Keamanan). State = true selama permintaan ke server berjalan.
/// Status disimpan di akun aktif ([AppUser.twoStep]) sehingga profil, banner, dan titik merah otomatis ikut berubah.
class SecurityViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// Menyelaraskan status dari server (mis. setelah login di HP lain). Gagal -> status lama dipertahankan.
  Future<void> sync() async {
    final auth = ref.read(authViewModelProvider.notifier);
    final user = ref.read(authViewModelProvider);
    if (user == null) return;
    try {
      final security = await ref.read(accountSecurityRepositoryProvider).getSecurity();
      final current = ref.read(authViewModelProvider);
      if (current == null || current.id != user.id) return; // akun sudah berganti
      if (current.twoStep != security.twoStep || current.email != (security.email ?? current.email) || current.phone != (security.phone ?? current.phone)) {
        auth.setUser(current.copyWith(twoStep: security.twoStep, email: security.email, phone: security.phone));
      }
    } on Exception {
      // diabaikan
    }
  }

  /// Menghidupkan / mematikan. Mengembalikan kunci terjemahan error, atau null bila berhasil.
  Future<String?> setTwoStep(bool enable) async {
    if (state) return null; // permintaan sebelumnya masih berjalan
    final user = ref.read(authViewModelProvider);
    if (user == null) return 'error_generic';
    // Kode dikirim ke EMAIL, jadi akun wajib punya email tertaut sebelum menghidupkannya
    if (enable && user.email == null) return 'twostep_need_email';

    state = true;
    try {
      final now = await ref.read(accountSecurityRepositoryProvider).setTwoStep(enable);
      final current = ref.read(authViewModelProvider);
      if (current != null) ref.read(authViewModelProvider.notifier).setUser(current.copyWith(twoStep: now));
      return null;
    } on ApiException catch (e) {
      if (e.code == 'email_required') return 'twostep_need_email';
      return e.statusCode == 0 ? 'login_network' : 'error_generic';
    } on Exception {
      return 'error_generic';
    } finally {
      state = false;
    }
  }
}

final securityViewModelProvider = NotifierProvider<SecurityViewModel, bool>(SecurityViewModel.new);
