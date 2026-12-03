import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/email_change_view_model.dart';

/// Profil > Detail Data Akun: halaman "Keamanan" berisi email penautan dan tombol "Ganti Penautan".
/// Email yang tampil mengikuti akun aktif, jadi langsung berubah setelah penggantian email berhasil.
class AccountDetailPage extends ConsumerStatefulWidget {
  const AccountDetailPage({super.key});

  @override
  ConsumerState<AccountDetailPage> createState() => _AccountDetailPageState();
}

class _AccountDetailPageState extends ConsumerState<AccountDetailPage> {
  static const Color _bg = Color(0xFFEEEEEE);
  bool _busy = false;

  /// "Ganti Penautan": server mengirim kode ke email LAMA lebih dulu, baru pindah ke halaman kode.
  Future<void> _change() async {
    if (_busy) return;
    setState(() => _busy = true);
    final vm = ref.read(emailChangeViewModelProvider.notifier);
    vm.start();
    final err = await vm.sendOldCode();
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      final lc = ref.read(languageProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(lc.t(err)), behavior: SnackBarBehavior.floating));
      return;
    }
    context.go(AppRoutes.changeEmailOld);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final email = ref.watch(authViewModelProvider)?.email ?? '';
    final rowStyle = AppTextStyles.dash(size: 11.5, weight: FontWeight.w700);

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.pop(),
                    child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.arrow_back_ios_new_rounded, size: 22)),
                  ),
                  Expanded(child: Center(child: Text(lc.t('sec_title'), style: AppTextStyles.dash(size: 24, weight: FontWeight.w800)))),
                  const SizedBox(width: 30),
                ],
              ),
              const SizedBox(height: 44),
              Text(lc.t('sec_email'), style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: const Color(0xFF7A7A7A))),
              const SizedBox(height: 10),
              _InfoCard(
                child: Row(
                  children: [
                    const Icon(Icons.mail_outline_rounded, size: 26),
                    const SizedBox(width: 27),
                    Expanded(child: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: rowStyle)),
                    const Icon(Icons.chevron_right_rounded, size: 26),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              _InfoCard(
                onTap: _change,
                child: Row(
                  children: [
                    const SizedBox(width: 53),
                    Expanded(child: Text(lc.t('sec_change'), style: rowStyle)),
                    _busy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.black))
                        : const Icon(Icons.chevron_right_rounded, size: 26),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.fromLTRB(27, 0, 22, 0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: child,
      ),
    );
  }
}
