import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/country_sheet.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/contact_link_view_model.dart';

/// Profil > Keamanan > Hubungkan: isi nomor telepon (atau email) yang akan ditautkan ke akun.
/// Langkah 1 dari 2; langkah 2 = [LinkVerifyPage]. Selesai -> pop(true) ke halaman Keamanan.
class LinkContactPage extends ConsumerStatefulWidget {
  const LinkContactPage({super.key});

  @override
  ConsumerState<LinkContactPage> createState() => _LinkContactPageState();
}

class _LinkContactPageState extends ConsumerState<LinkContactPage> {
  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;
  bool _submitted = false;
  bool _busy = false;

  bool get _isPhone => ref.read(contactLinkViewModelProvider).isPhone;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Cek format saja (dipakai juga saat mengetik setelah tombol Konfirmasi ditekan).
  String? _formatError() => _isPhone ? AuthValidators.linkPhoneError(_ctrl.text) : AuthValidators.linkEmailError(_ctrl.text);

  void _onChanged(String _) {
    if (_submitted) setState(() => _error = _formatError());
  }

  Future<void> _pickCountry() async {
    final vm = ref.read(contactLinkViewModelProvider.notifier);
    final picked = await showCountrySheet(context, ref.read(contactLinkViewModelProvider).country);
    if (picked != null) vm.setCountry(picked);
  }

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    _busy = true;
    final err = await ref.read(contactLinkViewModelProvider.notifier).submitContact(
          email: _isPhone ? '' : _ctrl.text,
          phone: _isPhone ? _ctrl.text : '',
        );
    _busy = false;
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _error = err;
        _shake++;
      });
      HapticFeedback.lightImpact();
      return;
    }
    FocusScope.of(context).unfocus();
    final linked = await context.push<bool>(AppRoutes.linkContactVerify);
    if (linked == true && mounted) context.pop(true); // kembali ke halaman Keamanan
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(contactLinkViewModelProvider);

    final field = vm.isPhone
        ? InputBox(
            key: const ValueKey('phone'),
            controller: _ctrl,
            errorText: _error == null ? null : lc.t(_error!),
            shakeTrigger: _shake,
            onChanged: _onChanged,
            onSubmitted: _submit,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(AuthValidators.maxLinkPhoneDigits + 1)],
            prefix: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pickCountry,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.country.iso, style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500)),
                  const SizedBox(width: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(vm.country.dial,
                        key: ValueKey(vm.country.dial),
                        style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500)),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Colors.black),
                  const SizedBox(width: 6),
                ],
              ),
            ),
          )
        : InputBox(
            key: const ValueKey('email'),
            controller: _ctrl,
            label: lc.t('email_label'),
            errorText: _error == null ? null : lc.t(_error!),
            shakeTrigger: _shake,
            onChanged: _onChanged,
            onSubmitted: _submit,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          );

    return AuthScaffold(
      step: 0,
      stepCount: 2,
      backgroundColor: const Color(0xFFEEEEEE),
      title: lc.t(vm.isPhone ? 'link_phone_title' : 'link_email_title'),
      subtitle: (style) => Text(lc.t(vm.isPhone ? 'link_phone_sub' : 'link_email_sub'), style: style),
      buttonLabel: lc.t('link_confirm'),
      onNext: _submit,
      child: field,
    );
  }
}
