import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/sign_up_view_model.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';

/// Sign Up langkah 2 dari 4: pendaftaran HANYA dengan email (nomor telepon tidak dipakai lagi).
/// Format email diperiksa di sini; email yang sudah terdaftar / gagal kirim diperiksa server.
/// Email valid -> kode verifikasi dikirim lewat email (Brevo) lalu pindah ke halaman kode.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _emailCtrl = TextEditingController();
  String? _error;
  int _shake = 0;
  bool _submitted = false; // sebelum Next ditekan, format yang salah tidak langsung diberi peringatan
  bool _busy = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  String? _formatError() => AuthValidators.contactFormatError(isPhone: false, email: _emailCtrl.text, phone: '');

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final err = await ref.read(signUpViewModelProvider.notifier).submitContact(isPhone: false, email: _emailCtrl.text, phone: '');
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() {
        _error = err;
        _shake++;
      });
      HapticFeedback.lightImpact();
      return;
    }
    context.go(AppRoutes.signUpVerify);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return AuthScaffold(
      step: 1,
      title: lc.t('reg_title'),
      subtitle: (style) => Text(lc.t('reg_sub'), style: style),
      buttonLabel: lc.t('next'),
      buttonLoading: _busy,
      onNext: _submit,
      child: InputBox(
        controller: _emailCtrl,
        label: lc.t('email_label'),
        errorText: _error == null ? null : lc.t(_error!),
        shakeTrigger: _shake,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
        onSubmitted: _submit,
        onChanged: (_) => setState(() {
          if (_error != null || _submitted) _error = _formatError();
        }),
      ),
    );
  }
}
