import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/core/widgets/top_toast_overlay.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/contact_link_view_model.dart';

/// Profil > Keamanan > Hubungkan, langkah 2 dari 2: masukkan kode verifikasi.
/// Kode dikirim server (sementara tampil di terminal backend). Benar -> kontak tertaut,
/// pop up "... Ditambahkan" muncul, lalu kembali ke halaman Keamanan.
class LinkVerifyPage extends ConsumerStatefulWidget {
  const LinkVerifyPage({super.key});

  @override
  ConsumerState<LinkVerifyPage> createState() => _LinkVerifyPageState();
}

class _LinkVerifyPageState extends ConsumerState<LinkVerifyPage> {
  static const int resendSeconds = 30; // lama hitung mundur kirim ulang (detik)
  static const Color _blue = Color(0xFF4B4BFF);

  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;

  Timer? _resendTimer;
  int _left = 0; // 0 = tampil "Kirim ulang"; >0 = hitung mundur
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
    unawaited(ref.read(contactLinkViewModelProvider.notifier).resendCode()); // kode lama jadi kedaluwarsa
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

  /// 81234567890 -> 8123 - 4567 - 890
  String _group(String n) {
    if (n.length <= 8) return n;
    return '${n.substring(0, 4)} - ${n.substring(4, 8)} - ${n.substring(8)}';
  }

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;
    final vm = ref.read(contactLinkViewModelProvider.notifier);
    final isPhone = ref.read(contactLinkViewModelProvider).isPhone;
    final err = await vm.confirm(_ctrl.text);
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
    // Pop up tampil di atas halaman Keamanan (overlay tetap hidup walau halaman ini sudah ditutup)
    unawaited(showTopToast(context, ref.read(languageProvider).t(isPhone ? 'link_phone_added' : 'link_email_added'), stay: const Duration(seconds: 3)));
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(contactLinkViewModelProvider);
    final isPhone = vm.isPhone;
    final target = isPhone ? '${vm.country.dial} ${_group(vm.phone)}' : vm.email;

    return AuthScaffold(
      step: 1,
      stepCount: 2,
      backgroundColor: const Color(0xFFEEEEEE),
      title: lc.t(isPhone ? 'verify_phone_title' : 'verify_email_title'),
      subtitle: (style) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(style: style, children: [
              TextSpan(text: lc.t(isPhone ? 'verify_phone_sub' : 'verify_email_sub')),
              TextSpan(text: target, style: style.copyWith(color: Colors.black, fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(height: 14),
          _resendRow(lc, style),
        ],
      ),
      buttonLabel: lc.t('link_confirm'),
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
