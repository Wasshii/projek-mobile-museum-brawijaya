import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/account/domain/entities/contact_link_exception.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Data alur ganti email yang sedang berjalan.
class EmailChangeState {
  const EmailChangeState({this.changeToken, this.newEmail = '', this.confirmToken});

  /// Token dari server setelah kode email LAMA benar.
  final String? changeToken;
  final String newEmail;

  /// Token dari server setelah kode email BARU benar (dipakai untuk konfirmasi).
  final String? confirmToken;

  EmailChangeState copyWith({String? changeToken, String? newEmail, String? confirmToken}) => EmailChangeState(
        changeToken: changeToken ?? this.changeToken,
        newEmail: newEmail ?? this.newEmail,
        confirmToken: confirmToken ?? this.confirmToken,
      );
}

/// Alur ganti email penautan: kode email lama -> email baru -> kode email baru -> konfirmasi.
/// Semua method mengembalikan KUNCI terjemahan error (String), atau null bila berhasil.
class EmailChangeViewModel extends Notifier<EmailChangeState> {
  @override
  EmailChangeState build() => const EmailChangeState();

  /// Mulai alur baru (data alur sebelumnya dibuang).
  void start() => state = const EmailChangeState();

  String get oldEmail => ref.read(authViewModelProvider)?.email ?? '';

  String _fail(Object e) {
    if (e is ContactLinkException) return e.errorKey;
    if (e is ApiException) return e.statusCode == 0 ? 'login_network' : 'error_generic';
    return 'error_generic';
  }

  /// Langkah 1 (dan "Kirim ulang"): kirim kode ke email lama. Kode sebelumnya otomatis kedaluwarsa di server.
  Future<String?> sendOldCode() async {
    try {
      await ref.read(emailChangeRepositoryProvider).sendOldCode();
      return null;
    } on Exception catch (e) {
      return _fail(e);
    }
  }

  /// Langkah 2: periksa kode email lama.
  Future<String?> verifyOld(String code) async {
    if (code.trim().isEmpty) return 'link_code_empty'; // "Masukkan Kode Terlebih Dahulu"
    try {
      final token = await ref.read(emailChangeRepositoryProvider).verifyOldCode(code.trim());
      state = state.copyWith(changeToken: token);
      return null;
    } on Exception catch (e) {
      return _fail(e);
    }
  }

  /// Langkah 3: periksa email baru lalu minta server mengirim kode ke email itu.
  Future<String?> sendNew(String raw) async {
    final email = raw.trim();
    final format = AuthValidators.linkEmailError(email); // kosong / typo / format salah
    if (format != null) return format;
    if (email.toLowerCase() == oldEmail.toLowerCase()) return 'chg_email_same';
    final token = state.changeToken;
    if (token == null) return 'forgot_reset_expired';
    try {
      await ref.read(emailChangeRepositoryProvider).sendNewCode(changeToken: token, newEmail: email);
      state = state.copyWith(newEmail: email);
      return null;
    } on Exception catch (e) {
      return _fail(e);
    }
  }

  /// "Kirim ulang" kode ke email baru (kode lama otomatis kedaluwarsa).
  Future<String?> resendNew() => sendNew(state.newEmail);

  /// Langkah 4: periksa kode email baru.
  Future<String?> verifyNew(String code) async {
    if (code.trim().isEmpty) return 'link_code_empty';
    final token = state.changeToken;
    if (token == null) return 'forgot_reset_expired';
    try {
      final confirm = await ref.read(emailChangeRepositoryProvider).verifyNewCode(
            changeToken: token,
            newEmail: state.newEmail,
            code: code.trim(),
          );
      state = state.copyWith(confirmToken: confirm);
      return null;
    } on Exception catch (e) {
      return _fail(e);
    }
  }

  /// Langkah 5: konfirmasi. Berhasil -> email di database berganti dan LANGSUNG tampil di semua layar
  /// (akun aktif diperbarui, tersimpan di HP).
  Future<String?> confirm() async {
    final token = state.confirmToken;
    if (token == null) return 'forgot_reset_expired';
    try {
      final saved = await ref.read(emailChangeRepositoryProvider).confirm(token);
      final user = ref.read(authViewModelProvider);
      if (user != null) ref.read(authViewModelProvider.notifier).setUser(user.copyWith(email: saved));
      state = const EmailChangeState();
      return null;
    } on Exception catch (e) {
      return _fail(e);
    }
  }
}

final emailChangeViewModelProvider = NotifierProvider<EmailChangeViewModel, EmailChangeState>(EmailChangeViewModel.new);
