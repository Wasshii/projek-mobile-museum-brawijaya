import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/forgot_password_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';

/// Lupa password, langkah 2 dari 2: password baru. Selama diproses, penunjuk memuat berputar di samping
/// password (2,5 detik); berhasil -> akun langsung masuk dan terbuka di tab Profil dengan pop up
/// "Password Berhasil Di Rubah".
class NewPasswordPage extends ConsumerStatefulWidget {
  const NewPasswordPage({super.key});

  @override
  ConsumerState<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends ConsumerState<NewPasswordPage> {
  /// Lama minimal penunjuk memuat.
  static const Duration loadingTime = Duration(milliseconds: 2500);

  final _ctrl = TextEditingController();
  bool _hidden = true;
  String? _error;
  int _shake = 0;
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    _submitted = true;
    final weak = AuthValidators.passwordError(_ctrl.text);
    if (weak != null) {
      setState(() {
        _error = weak;
        _shake++;
      });
      HapticFeedback.lightImpact();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    String? err;
    await Future.wait<Object?>([
      ref.read(forgotPasswordViewModelProvider.notifier).reset(_ctrl.text).then((e) => err = e),
      Future<void>.delayed(loadingTime),
    ]);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
        _shake++;
      });
      HapticFeedback.lightImpact();
      return;
    }
    // Akun sudah masuk (AuthViewModel): buka tab Profil + pop up "Password Berhasil Di Rubah"
    context.go(AppRoutes.dashboard, extra: AppRoutes.passwordChangedFlow);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return AuthScaffold(
      step: 1,
      stepCount: 2,
      title: lc.t('pw_title'),
      subtitle: (style) => SizedBox(width: 300, child: Text(lc.t('pw_sub'), style: style)),
      buttonLabel: lc.t('pw_change_btn'),
      onNext: _submit,
      child: InputBox(
        controller: _ctrl,
        label: lc.t('pw_label'),
        errorText: _error == null ? null : lc.t(_error!),
        shakeTrigger: _shake,
        obscureText: _hidden,
        autocorrect: false,
        keyboardType: TextInputType.visiblePassword,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s')), LengthLimitingTextInputFormatter(AuthValidators.maxPasswordLength)],
        onSubmitted: _submit,
        onChanged: (v) {
          if (_submitted) setState(() => _error = AuthValidators.passwordError(v));
        },
        suffix: _loading
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.6, color: Color(0xFFC8DC5A))),
              )
            : IconButton(
                onPressed: () => setState(() => _hidden = !_hidden),
                splashRadius: 20,
                icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.black, size: 22),
              ),
      ),
    );
  }
}
