import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Data lupa password yang sedang berjalan.
class ForgotPasswordState {
  const ForgotPasswordState({this.email = '', this.resetToken});
  final String email;

  /// Token singkat dari server setelah kode benar (dipakai untuk mengganti password).
  final String? resetToken;
}

/// Alur lupa password: email -> kode -> password baru -> langsung masuk.
/// Semua method mengembalikan KUNCI terjemahan error, atau null bila berhasil.
class ForgotPasswordViewModel extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  String _map(ApiException e) {
    if (e.statusCode == 0) return 'login_network';
    switch (e.code) {
      case 'email_not_found':
        return 'forgot_email_not_found';
      case 'code_invalid':
        return 'link_code_invalid';
      case 'code_expired':
        return 'link_code_expired';
      case 'reset_expired':
        return 'forgot_reset_expired';
      case 'password_same':
        return 'pw_same'; // password baru harus berbeda dari yang lama (tanpa pesan berhasil)
      case 'email_unavailable':
        return 'mail_unavailable';
      case 'rate_limited':
        return 'mail_rate_limited';
    }
    return 'error_generic';
  }

  /// Langkah 1: periksa email lalu minta server mengirim kode.
  Future<String?> sendCode(String email) async {
    final trimmed = email.trim().toLowerCase();
    if (trimmed.isEmpty) return 'login_email_first';
    final formatError = AuthValidators.contactFormatError(isPhone: false, email: trimmed, phone: '');
    if (formatError != null) return formatError;
    try {
      await ref.read(passwordResetRepositoryProvider).sendCode(trimmed);
      state = ForgotPasswordState(email: trimmed);
      return null;
    } on ApiException catch (e) {
      return _map(e);
    } on Exception {
      return 'error_generic';
    }
  }

  /// "Kirim ulang": kode lama otomatis kedaluwarsa di server.
  Future<String?> resend() => sendCode(state.email);

  /// Langkah 2: periksa kode.
  Future<String?> verify(String code) async {
    if (code.trim().isEmpty) return 'link_code_empty'; // "Masukkan Kode Terlebih Dahulu"
    try {
      final token = await ref.read(passwordResetRepositoryProvider).verifyCode(email: state.email, code: code.trim());
      state = ForgotPasswordState(email: state.email, resetToken: token);
      return null;
    } on ApiException catch (e) {
      return _map(e);
    } on Exception {
      return 'error_generic';
    }
  }

  /// Langkah 3: password baru (aturan di AuthValidators). Berhasil -> akun langsung masuk.
  Future<String?> reset(String password) async {
    final token = state.resetToken;
    if (token == null) return 'forgot_reset_expired';
    final weak = AuthValidators.passwordError(password);
    if (weak != null) return weak;
    try {
      final user = await ref.read(passwordResetRepositoryProvider).resetPassword(resetToken: token, password: password);
      ref.read(authViewModelProvider.notifier).setUser(user);
      state = const ForgotPasswordState();
      return null;
    } on ApiException catch (e) {
      return _map(e);
    } on Exception {
      return 'error_generic';
    }
  }
}

final forgotPasswordViewModelProvider = NotifierProvider<ForgotPasswordViewModel, ForgotPasswordState>(ForgotPasswordViewModel.new);
