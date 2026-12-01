import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/sign_up_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_toggle.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/country_sheet.dart';

/// Sign Up langkah 2: daftar dengan Email atau Phone.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isPhone = false;
  String? _error;
  int _shake = 0;
  bool _submitted = false;
  bool _busy = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  /// Cek format saja (dipakai juga saat mengetik setelah Next ditekan).
  /// Aturannya ada di AuthValidators; "sudah terdaftar" dijawab ViewModel -> repository.
  String? _formatError() =>
      AuthValidators.contactFormatError(isPhone: _isPhone, email: _emailCtrl.text, phone: _phoneCtrl.text);

  void _onChanged(String _) {
    if (_submitted) setState(() => _error = _formatError());
  }

  void _setMode(bool phone) {
    if (phone == _isPhone) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isPhone = phone;
      _error = null;
      _submitted = false;
    });
  }

  Future<void> _pickCountry() async {
    final signUp = ref.read(signUpViewModelProvider.notifier);
    final picked = await showCountrySheet(context, ref.read(signUpViewModelProvider).country);
    if (picked != null) signUp.setCountry(picked);
  }

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    final vm = ref.read(signUpViewModelProvider.notifier);
    _busy = true;
    final err = await vm.submitContact(isPhone: _isPhone, email: _emailCtrl.text, phone: _phoneCtrl.text);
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
    context.go(AppRoutes.signUpVerify);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(signUpViewModelProvider); // SignUpState

    final field = _isPhone
        ? InputBox(
            key: const ValueKey('phone'),
            controller: _phoneCtrl,
            errorText: _error == null ? null : lc.t(_error!),
            shakeTrigger: _shake,
            onChanged: _onChanged,
            onSubmitted: _submit,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(14)],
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
            controller: _emailCtrl,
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
      step: 1,
      title: lc.t('reg_title'),
      subtitle: (style) => Text(lc.t('reg_sub'), style: style),
      buttonLabel: lc.t('next'),
      onNext: _submit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthToggle(
            isRight: _isPhone,
            leftLabel: lc.t('tab_email'),
            rightLabel: lc.t('tab_phone'),
            onChanged: _setMode,
          ),
          const SizedBox(height: 28),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: field,
          ),
        ],
      ),
    );
  }
}
