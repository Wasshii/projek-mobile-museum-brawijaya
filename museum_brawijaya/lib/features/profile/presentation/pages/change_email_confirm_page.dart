import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/email_change_view_model.dart';

/// Ganti email penautan, tahap 4: konfirmasi.
/// Konfirmasi -> animasi loading 3 detik (proses ke server berjalan bersamaan) -> pop up centang
/// "Email penautan telah diganti" -> halaman Keamanan dengan email baru.
class ChangeEmailConfirmPage extends ConsumerStatefulWidget {
  const ChangeEmailConfirmPage({super.key});

  @override
  ConsumerState<ChangeEmailConfirmPage> createState() => _ChangeEmailConfirmPageState();
}

class _ChangeEmailConfirmPageState extends ConsumerState<ChangeEmailConfirmPage> {
  static const Duration _loadingTime = Duration(seconds: 3);

  late final String _newEmail = ref.read(emailChangeViewModelProvider).newEmail; // tetap tampil walau data alur direset
  bool _loading = false;
  String? _error;

  Future<void> _confirm() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final vm = ref.read(emailChangeViewModelProvider.notifier);
    final results = await Future.wait<String?>([vm.confirm(), Future<String?>.delayed(_loadingTime)]);
    if (!mounted) return;
    final err = results.first;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    await showBlurNotice(context, ref.read(languageProvider).t('chg_done'));
    if (!mounted) return;
    context.go(AppRoutes.accountDetail);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    return AuthScaffold(
      step: 3,
      stepCount: 4,
      title: lc.t('chg_confirm_title'),
      subtitle: (style) => Text(lc.t('chg_confirm_sub'), style: style),
      buttonLabel: lc.t('link_confirm'),
      buttonLoading: _loading,
      onNext: _confirm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(border: Border.all(color: Colors.black, width: 2), borderRadius: BorderRadius.circular(16)),
            child: Text(_newEmail, style: AppTextStyles.dash(size: 15, weight: FontWeight.w700)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(lc.t(_error!), style: AppTextStyles.body(size: 13).copyWith(color: const Color(0xFFE53935))),
          ],
        ],
      ),
    );
  }
}
