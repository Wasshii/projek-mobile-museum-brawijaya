import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Data login yang sedang berjalan (password hanya disimpan sementara untuk "kirim ulang kode").
class LoginState {
  const LoginState({this.isPhone = false, this.contact = '', this.password = ''});

  final bool isPhone;
  final String contact; // email
  final String password;
}

/// Hasil langkah 1 login.
class LoginOutcome {
  const LoginOutcome.error(String this.errorKey) : needsCode = false;
  const LoginOutcome.signedIn()
      : errorKey = null,
        needsCode = false;
  const LoginOutcome.needsCode()
      : errorKey = null,
        needsCode = true;

  /// Kunci terjemahan error; null bila berhasil.
  final String? errorKey;

  /// true = Verifikasi Dua Langkah hidup: lanjut ke halaman kode. false (tanpa error) = akun sudah masuk.
  final bool needsCode;
}

/// Alur login: email + password -> (bila Verifikasi Dua Langkah hidup) kode dari email -> masuk.
class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  Future<LoginOutcome> requestLogin({required bool isPhone, required String contact, required String password}) async {
    try {
      final result = await ref.read(loginDataSourceProvider).requestLogin(isPhone: isPhone, contact: contact, password: password);
      if (!result.requiresCode) {
        ref.read(authViewModelProvider.notifier).setUser(result.user!.toEntity()); // akun langsung masuk
        state = const LoginState();
        return const LoginOutcome.signedIn();
      }
      state = LoginState(isPhone: isPhone, contact: contact, password: password);
      return const LoginOutcome.needsCode();
    } on ApiException catch (e) {
      if (e.statusCode == 401) return const LoginOutcome.error('login_invalid');
      if (e.code == 'email_unavailable') return const LoginOutcome.error('mail_unavailable');
      if (e.statusCode == 0) return const LoginOutcome.error('login_network');
      return const LoginOutcome.error('error_generic');
    } on Exception {
      return const LoginOutcome.error('error_generic');
    }
  }

  /// Kirim ulang kode (memakai data login sebelumnya). Mengembalikan kunci error atau null.
  Future<String?> resend() async => (await requestLogin(isPhone: state.isPhone, contact: state.contact, password: state.password)).errorKey;

  Future<String?> verify(String code) async {
    final empty = AuthValidators.codeError(code);
    if (empty != null) return empty;
    try {
      final dto = await ref.read(loginDataSourceProvider).verifyLogin(contact: state.contact, code: code.trim());
      ref.read(authViewModelProvider.notifier).setUser(dto.toEntity());
      state = const LoginState(); // password dibuang dari memori
      return null;
    } on ApiException catch (e) {
      if (e.statusCode == 400) return 'login_code_invalid';
      if (e.statusCode == 0) return 'login_network';
      return 'error_generic';
    } on Exception {
      return 'error_generic';
    }
  }
}

final loginViewModelProvider = NotifierProvider<LoginViewModel, LoginState>(LoginViewModel.new);
