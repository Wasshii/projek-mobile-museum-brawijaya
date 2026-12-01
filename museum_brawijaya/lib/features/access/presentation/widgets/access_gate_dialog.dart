import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/black_button.dart';
import 'package:museum_brawijaya/core/widgets/blur_dialog.dart';
import 'package:museum_brawijaya/core/widgets/input_box.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';

/// Gerbang Kode Akses (mengembalikan true jika kode valid).
Future<bool?> showAccessGateDialog(BuildContext context) =>
    showBlurDialog<bool>(context, (anim) => _GateDialog(anim: anim));

class _GateDialog extends ConsumerStatefulWidget {
  const _GateDialog({required this.anim});
  final Animation<double> anim;
  @override
  ConsumerState<_GateDialog> createState() => _GateDialogState();
}

class _GateDialogState extends ConsumerState<_GateDialog> {
  final _ctrl = TextEditingController();
  String? _error;
  int _shake = 0;
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _showError() {
    setState(() {
      _error = 'code_invalid';
      _shake++;
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final access = ref.read(accessViewModelProvider.notifier);
    final code = _ctrl.text.trim();
    if (code.isEmpty) {
      _showError();
      return;
    }
    _busy = true;
    final ok = await access.submitCode(code); // diperiksa oleh ViewModel -> repository
    _busy = false;
    if (!mounted) return;
    if (!ok) {
      _showError();
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return BlurFrame(
      anim: widget.anim,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(60)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(false),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(14, 8, 16, 8),
                        child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: Colors.black),
                      ),
                    ),
                  ),
                  Text(lc.t('gate_title'), style: AppTextStyles.body(size: 22, color: Colors.black, weight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(lc.t('gate_sub'),
                textAlign: TextAlign.center, style: AppTextStyles.body(size: 15, color: Colors.black, weight: FontWeight.w500)),
            const SizedBox(height: 22),
            InputBox(
              controller: _ctrl,
              label: lc.t('fb_code_label'),
              errorText: _error == null ? null : lc.t(_error!),
              shakeTrigger: _shake,
              autocorrect: false,
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              onSubmitted: _confirm,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 190,
              child: BlackButton(label: lc.t('confirm'), onTap: _confirm, textStyle: AppTextStyles.body()),
            ),
          ],
        ),
      ),
    );
  }
}
