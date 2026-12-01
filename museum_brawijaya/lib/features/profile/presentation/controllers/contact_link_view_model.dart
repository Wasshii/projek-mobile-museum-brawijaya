import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/country.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Data penautan yang sedang berjalan.
class ContactLinkState {
  ContactLinkState({this.isPhone = true, Country? country, this.email = '', this.phone = ''})
      : country = country ?? kCountries.first;

  /// true = menautkan nomor telepon; false = menautkan email.
  final bool isPhone;
  final Country country;
  final String email;
  final String phone; // angka saja, tanpa 0 di depan & tanpa kode negara

  /// Tujuan verifikasi: email, atau nomor lengkap dengan kode negara.
  String get contact => isPhone ? '${country.dial}$phone' : email;

  ContactLinkState copyWith({Country? country, String? email, String? phone}) => ContactLinkState(
        isPhone: isPhone,
        country: country ?? this.country,
        email: email ?? this.email,
        phone: phone ?? this.phone,
      );
}

/// Alur menautkan email / nomor telepon kedua (form -> kode -> tersimpan).
///
/// ViewModel ini hanya MENGOORDINASIKAN; aturan bisnisnya ada di use case
/// (RequestContactLink, ConfirmContactLink). Semua method yang menerima input mengembalikan
/// KUNCI terjemahan error (String) atau null bila berhasil.
class ContactLinkViewModel extends Notifier<ContactLinkState> {
  @override
  ContactLinkState build() => ContactLinkState();

  /// Mulai penautan baru: [isPhone] true = nomor telepon, false = email.
  void start({required bool isPhone}) => state = ContactLinkState(isPhone: isPhone);

  void setCountry(Country country) {
    if (country == state.country) return;
    state = state.copyWith(country: country);
  }

  /// Langkah 1: periksa isian lalu minta server mengirim kode.
  Future<String?> submitContact({required String email, required String phone}) async {
    try {
      final result = await ref.read(requestContactLinkProvider)(
        isPhone: state.isPhone,
        email: email,
        phone: phone,
        country: state.country,
      );
      if (!result.isOk) return result.errorKey;
      state = state.copyWith(email: email.trim().toLowerCase(), phone: result.cleanedPhone);
      return null;
    } on ApiException catch (e) {
      return e.statusCode == 0 ? 'login_network' : 'error_generic';
    } on Exception {
      return 'error_generic';
    }
  }

  /// "Kirim ulang" kode. Kode lama otomatis menjadi kedaluwarsa di server.
  Future<void> resendCode() async {
    try {
      await ref.read(contactLinkRepositoryProvider).sendCode(isPhone: state.isPhone, contact: state.contact);
    } on Exception {
      // Gagal kirim ulang tidak mengubah tampilan; pengguna bisa menekan lagi nanti.
    }
  }

  /// Langkah 2: periksa kode. Bila benar, akun aktif langsung memakai kontak barunya.
  Future<String?> confirm(String code) async {
    try {
      final result = await ref.read(confirmContactLinkProvider)(isPhone: state.isPhone, contact: state.contact, code: code);
      final saved = result.contact;
      if (saved == null) return result.errorKey;

      final user = ref.read(authViewModelProvider);
      if (user != null) {
        ref.read(authViewModelProvider.notifier).setUser(
              state.isPhone ? user.copyWith(phone: saved) : user.copyWith(email: saved),
            );
      }
      return null;
    } on ApiException catch (e) {
      return e.statusCode == 0 ? 'login_network' : 'error_generic';
    } on Exception {
      return 'error_generic';
    }
  }
}

final contactLinkViewModelProvider = NotifierProvider<ContactLinkViewModel, ContactLinkState>(ContactLinkViewModel.new);
