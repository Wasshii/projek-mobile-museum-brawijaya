import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/forgot_password_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/login_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';

/// Login: HANYA email + password. Bila Verifikasi Dua Langkah akun itu hidup, lanjut ke halaman kode dari email;
/// bila mati, password benar langsung masuk ke dashboard. "Lupa Password ?" membuka alur ganti password.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  static const Color _link = Color(0xFF4B4BFF);

  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  String? _emailError;
  String? _passwordError;
  int _shake = 0;
  bool _submitted = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _emailCheck() => AuthValidators.contactFormatError(isPhone: false, email: _email.text, phone: '');
  String? _passwordCheck() => _password.text.isEmpty ? 'pw_empty' : null;

  void _onChanged() {
    if (_submitted) {
      setState(() {
        _emailError = _emailCheck();
        _passwordError = _passwordCheck();
      });
    }
  }

  void _fail({String? email, String? password}) {
    setState(() {
      _emailError = email;
      _passwordError = password;
      _shake++;
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    final emailError = _emailCheck();
    final passwordError = _passwordCheck();
    if (emailError != null || passwordError != null) return _fail(email: emailError, password: passwordError);

    _busy = true;
    final outcome = await ref.read(loginViewModelProvider.notifier).requestLogin(
          isPhone: false,
          contact: _email.text.trim().toLowerCase(),
          password: _password.text,
        );
    _busy = false;
    if (!mounted) return;
    if (outcome.errorKey != null) return _fail(password: outcome.errorKey); // salah email / password, atau jaringan
    FocusScope.of(context).unfocus();
    context.go(outcome.needsCode ? AppRoutes.loginVerify : AppRoutes.dashboard); // 2 langkah hidup -> kode; mati -> masuk
  }

  /// "Lupa Password ?": email wajib terisi, lalu kode dikirim ke email itu.
  Future<void> _forgot() async {
    if (_busy) return;
    _busy = true;
    final err = await ref.read(forgotPasswordViewModelProvider.notifier).sendCode(_email.text);
    _busy = false;
    if (!mounted) return;
    if (err != null) return _fail(email: err);
    FocusScope.of(context).unfocus();
    context.push(AppRoutes.forgotVerify);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return AuthScaffold(
      step: 0,
      stepCount: 2,
      title: lc.t('login_title'),
      subtitle: (style) => Text(lc.t('login_sub'), style: style),
      buttonLabel: lc.t('next'),
      onNext: _submit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InputBox(
            controller: _email,
            label: lc.t('email_label'),
            errorText: _emailError == null ? null : lc.t(_emailError!),
            shakeTrigger: _shake,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
            onChanged: (_) => _onChanged(),
            onSubmitted: () => FocusScope.of(context).nextFocus(),
          ),
          const SizedBox(height: 18),
          InputBox(
            controller: _password,
            label: lc.t('password_label'),
            errorText: _passwordError == null ? null : lc.t(_passwordError!),
            shakeTrigger: _shake,
            obscureText: _hidden,
            autocorrect: false,
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
            onChanged: (_) => _onChanged(),
            onSubmitted: _submit,
            suffix: IconButton(
              onPressed: () => setState(() => _hidden = !_hidden),
              splashRadius: 20,
              icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.black, size: 22),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _forgot,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 4, 8),
                child: Text(lc.t('login_forgot'), style: AppTextStyles.body(size: 14, color: _link)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
