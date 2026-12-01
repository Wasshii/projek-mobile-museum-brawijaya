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

/// Sign Up langkah 4: buat password baru.
/// Tidak ada tombol kembali (panah disembunyikan & tombol back sistem diblokir).
class PasswordPage extends ConsumerStatefulWidget {
  const PasswordPage({super.key});
  @override
  ConsumerState<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends ConsumerState<PasswordPage> {
  final _ctrl = TextEditingController();
  bool _hidden = true; // true = password disembunyikan
  String? _error;
  int _shake = 0;
  bool _submitted = false;
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Aturan password ada di AuthValidators.
  String? _check(String v) => AuthValidators.passwordError(v);

  Future<void> _submit() async {
    if (_busy) return;
    _submitted = true;
    final vm = ref.read(signUpViewModelProvider.notifier);
    _busy = true;
    final err = await vm.register(_ctrl.text); // validasi + buat akun lewat repository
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
    // Akun sudah menjadi akun aktif (AuthViewModel), jadi langsung ke dashboard.
    context.go(AppRoutes.dashboard, extra: true); // extra: true = tampilkan pop up Informasi
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return PopScope(
      canPop: false, // user wajib mengisi password baru
      child: AuthScaffold(
        step: 3,
        showBack: false,
        title: lc.t('pw_title'),
        subtitle: (style) => Text(lc.t('pw_sub'), style: style),
        buttonLabel: lc.t('create_account'),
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
            if (_submitted) setState(() => _error = _check(v));
          },
          // Tombol tampilkan / sembunyikan password (di dalam kolom, sisi kanan)
          suffix: IconButton(
            onPressed: () => setState(() => _hidden = !_hidden),
            splashRadius: 20,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                key: ValueKey(_hidden),
                color: Colors.black,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
