import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/login_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';

/// Login langkah 2: masukkan kode verifikasi yang dikirim ke email / nomor telepon akun.
class LoginVerifyPage extends ConsumerStatefulWidget {
  const LoginVerifyPage({super.key});
  @override
  ConsumerState<LoginVerifyPage> createState() => _LoginVerifyPageState();
}

class _LoginVerifyPageState extends ConsumerState<LoginVerifyPage> {
  static const int resendSeconds = 30;
  static const Color _blue = Color(0xFF4B4BFF);

  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;
  Timer? _resendTimer;
  int _left = 0;
  bool _busy = false;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _startResend() {
    if (_left > 0) return;
    FocusScope.of(context).unfocus();
    unawaited(ref.read(loginViewModelProvider.notifier).resend());
    setState(() => _left = resendSeconds);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  Widget _resendRow(AppLocalizer lc, TextStyle style) {
    final waiting = _left > 0;
    return Row(
      children: [
        Text(lc.t('resend_q'), style: style),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: waiting ? null : _startResend,
          child: Text(
            waiting ? '$_left ${lc.t('resend_left')}' : lc.t('resend'),
            style: style.copyWith(color: _blue, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;
    final err = await ref.read(loginViewModelProvider.notifier).verify(_ctrl.text);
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
    context.go(AppRoutes.dashboard); // akun sudah masuk (AuthViewModel)
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final login = ref.watch(loginViewModelProvider);
    final isPhone = login.isPhone;

    return AuthScaffold(
      step: 1,
      stepCount: 2, // alur Login hanya 2 langkah (Login -> Verifikasi)
      title: lc.t(isPhone ? 'verify_phone_title' : 'verify_email_title'),
      subtitle: (style) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(style: style, children: [
              TextSpan(text: lc.t(isPhone ? 'verify_phone_sub' : 'verify_email_sub')),
              TextSpan(text: login.contact, style: style.copyWith(color: Colors.black, fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(height: 14),
          _resendRow(lc, style),
        ],
      ),
      buttonLabel: lc.t('login'),
      onNext: _submit,
      child: InputBox(
        controller: _ctrl,
        label: lc.t('code_label'),
        errorText: _error == null ? null : lc.t(_error!),
        shakeTrigger: _shake,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(AuthValidators.verificationCodeLength),
        ],
        onSubmitted: _submit,
        onChanged: (_) => setState(() {
          if (_error != null && _ctrl.text.trim().isNotEmpty) _error = null;
        }),
      ),
    );
  }
}
