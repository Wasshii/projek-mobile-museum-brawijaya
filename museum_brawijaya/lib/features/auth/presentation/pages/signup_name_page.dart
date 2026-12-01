import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/step_header.dart';
import 'package:museum_brawijaya/features/auth/domain/validators/auth_validators.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/sign_up_view_model.dart';

/// Sign Up langkah 1 dari 4: isi nama lengkap.
class SignUpNamePage extends ConsumerStatefulWidget {
  const SignUpNamePage({super.key});
  @override
  ConsumerState<SignUpNamePage> createState() => _SignUpNamePageState();
}

class _SignUpNamePageState extends ConsumerState<SignUpNamePage> with SingleTickerProviderStateMixin {
  static const Color errorColor = Color(0xFFFF2D2D);

  final _ctrl = TextEditingController();
  late final AnimationController _shake =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  String? _errorKey; // null = tidak ada error
  bool _submitted = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _shake.dispose();
    super.dispose();
  }

  // Aturan nama (min/maks karakter) ada di AuthValidators.
  String? _check(String value) => AuthValidators.nameError(value);

  void _onChanged(String v) {
    // Setelah user pernah menekan Next, pesan error ikut diperbarui saat mengetik
    if (_submitted) setState(() => _errorKey = _check(v));
  }

  void _submit() {
    _submitted = true;
    final err = _check(_ctrl.text);
    if (err != null) {
      setState(() => _errorKey = err);
      _shake.forward(from: 0); // getar kecil
      HapticFeedback.lightImpact();
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(signUpViewModelProvider.notifier).start(_ctrl.text); // mulai pendaftaran baru dengan nama ini
    context.go(AppRoutes.signUpContact);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final hasError = _errorKey != null;
    final borderColor = hasError ? errorColor : Colors.black;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                StepHeader(count: 4, active: 0, onBack: () => context.pop()),
                const SizedBox(height: 44),
                Text(lc.t('name_title'), style: AppTextStyles.title()),
                const SizedBox(height: 12),
                Text(lc.t('name_sub'), style: AppTextStyles.body(size: 14)),

                // Pesan error: muncul dengan geser + fade, tinggi menyesuaikan halus
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  alignment: Alignment.topLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero).animate(anim),
                        child: child,
                      ),
                    ),
                    child: hasError
                        ? Padding(
                            key: ValueKey(_errorKey),
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: errorColor, size: 20),
                                const SizedBox(width: 8),
                                Expanded(child: Text(lc.t(_errorKey!), style: AppTextStyles.body(size: 14, color: errorColor))),
                              ],
                            ),
                          )
                        : const SizedBox(key: ValueKey('none'), width: double.infinity),
                  ),
                ),
                const SizedBox(height: 16),

                // Kolom input + animasi getar saat error
                AnimatedBuilder(
                  animation: _shake,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(math.sin(_shake.value * math.pi * 5) * 7 * (1 - _shake.value), 0),
                    child: child,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderColor, width: 2.5),
                    ),
                    child: TextField(
                      controller: _ctrl,
                      onChanged: _onChanged,
                      onSubmitted: (_) => _submit(),
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      cursorColor: Colors.black,
                      style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500),
                      inputFormatters: [
                        // Hanya huruf & spasi (tanpa angka/simbol)
                        FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{M} ]', unicode: true)),
                        LengthLimitingTextInputFormatter(AuthValidators.maxNameLength),
                      ],
                      decoration: InputDecoration(
                        // Label otomatis mengecil & naik ke atas saat diklik / ada isi,
                        // dan kembali turun saat kosong (animasi bawaan Flutter).
                        labelText: lc.t('name_label'),
                        labelStyle: AppTextStyles.body(size: 15, color: Colors.black),
                        floatingLabelStyle: AppTextStyles.body(size: 12, color: hasError ? errorColor : const Color(0xFF777777)),
                        floatingLabelBehavior: FloatingLabelBehavior.auto,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                      ),
                    ),
                  ),
                ),

                const Spacer(),
                BlackButton(label: lc.t('next'), onTap: _submit, textStyle: AppTextStyles.body()),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
