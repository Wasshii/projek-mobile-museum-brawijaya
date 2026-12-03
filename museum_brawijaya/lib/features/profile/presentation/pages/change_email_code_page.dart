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
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/email_change_view_model.dart';

/// Ganti email penautan, halaman kode verifikasi. Satu halaman untuk dua tahap:
/// - [forNewEmail] false: tahap 1, kode yang dikirim ke email LAMA.
/// - [forNewEmail] true : tahap 3, kode yang dikirim ke email BARU.
/// Peringatan sama seperti login / lupa password: kode kosong, salah, atau kedaluwarsa. "Kirim ulang" menjadi
/// hitung mundur 30 detik; kode lama otomatis kedaluwarsa di server begitu kode baru dikirim.
class ChangeEmailCodePage extends ConsumerStatefulWidget {
  const ChangeEmailCodePage({super.key, required this.forNewEmail});
  final bool forNewEmail;

  @override
  ConsumerState<ChangeEmailCodePage> createState() => _ChangeEmailCodePageState();
}

class _ChangeEmailCodePageState extends ConsumerState<ChangeEmailCodePage> {
  static const int resendSeconds = 30;
  static const Color _blue = Color(0xFF4B4BFF);

  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;
  Timer? _timer;
  int _left = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startCountdown(); // kode baru saja dikirim dari halaman sebelumnya
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _left = resendSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    if (_left > 0) return;
    FocusScope.of(context).unfocus();
    setState(_startCountdown);
    final vm = ref.read(emailChangeViewModelProvider.notifier);
    final err = widget.forNewEmail ? await vm.resendNew() : await vm.sendOldCode();
    if (err != null && mounted) setState(() => _error = err);
  }

  Widget _resendRow(AppLocalizer lc, TextStyle style) {
    final waiting = _left > 0;
    return Row(
      children: [
        Text(lc.t('resend_q'), style: style),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: waiting ? null : _resend,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              waiting ? '$_left ${lc.t('resend_left')}' : lc.t('resend'),
              key: ValueKey(waiting),
              style: style.copyWith(color: _blue, fontWeight: FontWeight.w500),
            ),
          ),
        ),  
      ],
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;
    final vm = ref.read(emailChangeViewModelProvider.notifier);
    final err = widget.forNewEmail ? await vm.verifyNew(_ctrl.text) : await vm.verifyOld(_ctrl.text);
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
    context.go(widget.forNewEmail ? AppRoutes.changeEmailConfirm : AppRoutes.changeEmailNew);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final state = ref.watch(emailChangeViewModelProvider);
    final email = widget.forNewEmail ? state.newEmail : ref.read(emailChangeViewModelProvider.notifier).oldEmail;
    return AuthScaffold(
      step: widget.forNewEmail ? 2 : 0,
      stepCount: 4,
      title: lc.t(widget.forNewEmail ? 'chg_new_verify_title' : 'chg_old_title'),
      subtitle: (style) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(TextSpan(style: style, children: [
            TextSpan(text: lc.t('verify_email_sub')),
            TextSpan(text: email, style: style.copyWith(color: Colors.black, fontWeight: FontWeight.w800)),
          ])),
          const SizedBox(height: 14),
          _resendRow(lc, style),
        ],
      ),
      buttonLabel: lc.t('next'),
      onNext: _submit,
      child: InputBox(
        controller: _ctrl,
        label: lc.t('code_label'),
        errorText: _error == null ? null : lc.t(_error!),
        shakeTrigger: _shake,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(AuthValidators.verificationCodeLength)],
        onSubmitted: _submit,
        onChanged: (_) => setState(() {
          if (_error != null && _ctrl.text.trim().isNotEmpty) _error = null;
        }),
      ),
    );
  }
}
