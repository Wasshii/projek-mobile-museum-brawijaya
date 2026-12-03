import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/registration_request.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Data pendaftaran yang sudah terkumpul.
class SignUpState {
  SignUpState({
    this.name = '',
    this.isPhone = false,
    this.email = '',
    Country? country,
    this.phone = '',
  }) : country = country ?? kCountries.first;

  final String name;
  final bool isPhone;
  final String email;
  final Country country;
  final String phone; // angka saja, tanpa 0 di depan & tanpa kode negara

  /// Tujuan verifikasi: email, atau nomor lengkap dengan kode negara.
  String get contact => isPhone ? '${country.dial}$phone' : email;

  SignUpState copyWith({String? name, bool? isPhone, String? email, Country? country, String? phone}) => SignUpState(
        name: name ?? this.name,
        isPhone: isPhone ?? this.isPhone,
        email: email ?? this.email,
        country: country ?? this.country,
        phone: phone ?? this.phone,
      );
}

/// Alur pendaftaran 4 langkah (nama -> email/telepon -> kode -> password).
///
/// ViewModel ini hanya MENGOORDINASIKAN: aturan bisnisnya ada di use case
/// (SubmitContact, VerifyCode, RegisterUser) di lapisan domain.
/// Satu instance dipakai bersama semua halaman pendaftaran; panggil [start]
/// di langkah pertama untuk mengosongkan data.
///
/// Semua method yang menerima input mengembalikan KUNCI terjemahan error
/// (String) atau null bila berhasil, sehingga halaman tinggal menampilkannya.
class SignUpViewModel extends Notifier<SignUpState> {
  @override
  SignUpState build() => SignUpState();

  /// Langkah 1 selesai: mulai pendaftaran baru dengan [name] ini.
  void start(String name) => state = SignUpState(name: name.trim());

  void setCountry(Country country) {
    if (country == state.country) return;
    state = state.copyWith(country: country);
  }

  /// Langkah 2: periksa format + apakah sudah terdaftar, lalu minta server mengirim kode.
  Future<String?> submitContact({required bool isPhone, required String email, required String phone}) async {
    try {
      final result = await ref.read(submitContactProvider)(
        isPhone: isPhone,
        email: email,
        phone: phone,
        country: state.country,
      );
      if (!result.isOk) return result.errorKey;
      state = state.copyWith(isPhone: isPhone, email: email.trim(), phone: result.cleanedPhone);
      return null;
    } on ApiException catch (e) {
      if (e.code == 'email_unavailable') return 'mail_unavailable'; // Brevo belum bisa mengirim email
      if (e.code == 'rate_limited') return 'mail_rate_limited';
      return e.statusCode == 0 ? 'login_network' : 'error_generic'; // 0 = server tidak terjangkau
    } on Exception {
      return 'error_generic';
    }
  }

  /// Langkah 3: periksa kode verifikasi.
  Future<String?> verifyCode(String code) async {
    try {
      return await ref.read(verifyCodeProvider)(contact: state.contact, code: code);
    } on ApiException catch (e) {
      return e.statusCode == 0 ? 'login_network' : 'error_generic'; // 0 = server tidak terjangkau
    } on Exception {
      return 'error_generic';
    }
  }

  /// "Kirim ulang" kode verifikasi.
  Future<void> resendCode() async {
    try {
      await ref.read(authRepositoryProvider).sendVerificationCode(isPhone: state.isPhone, contact: state.contact);
    } on Exception {
      // Gagal kirim ulang tidak mengubah tampilan; user bisa menekan lagi nanti.
    }
  }

  /// Langkah 4: buat akun. Jika berhasil, akun langsung menjadi akun aktif.
  Future<String?> register(String password) async {
    try {
      final s = state;
      final result = await ref.read(registerUserProvider)(RegistrationRequest(
        name: s.name,
        isPhone: s.isPhone,
        email: s.email,
        country: s.country,
        phone: s.phone,
        password: password,
      ));
      final user = result.user;
      if (user == null) return result.errorKey;
      ref.read(authViewModelProvider.notifier).setUser(user);
      return null;
    } on ApiException catch (e) {
      // Email / nomor ini baru saja dipakai orang lain (kasus langka)
      if (e.statusCode == 0) return 'login_network'; // server tidak terjangkau
      if (e.code == 'contact_taken') return state.isPhone ? 'phone_taken' : 'email_taken';
      return 'error_generic';
    } on Exception {
      return 'error_generic';
    }
  }
}

final signUpViewModelProvider = NotifierProvider<SignUpViewModel, SignUpState>(SignUpViewModel.new);
