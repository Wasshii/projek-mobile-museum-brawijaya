import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/email_change_view_model.dart';

/// Ganti email penautan, tahap 2: masukkan email penautan yang BARU.
/// Peringatan: kosong, format salah / typo, sama dengan email lama, atau sudah dipakai akun lain.
/// Email valid dan berbeda -> server mengirim kode ke email baru, lalu pindah ke halaman kode.
class ChangeEmailNewPage extends ConsumerStatefulWidget {
  const ChangeEmailNewPage({super.key});

  @override
  ConsumerState<ChangeEmailNewPage> createState() => _ChangeEmailNewPageState();
}

class _ChangeEmailNewPageState extends ConsumerState<ChangeEmailNewPage> {
  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final err = await ref.read(emailChangeViewModelProvider.notifier).sendNew(_ctrl.text);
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
    context.go(AppRoutes.changeEmailVerify);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return AuthScaffold(
      step: 1,
      stepCount: 4,
      title: lc.t('chg_new_title'),
      subtitle: (style) => Text(lc.t('chg_new_sub'), style: style),
      buttonLabel: lc.t('next'),
      buttonLoading: _busy,
      onNext: _submit,
      child: InputBox(
        controller: _ctrl,
        label: lc.t('email_label'),
        errorText: _error == null ? null : lc.t(_error!),
        shakeTrigger: _shake,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
        onSubmitted: _submit,
        onChanged: (_) => setState(() => _error = null),
      ),
    );
  }
}
