import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_sheet.dart';
import 'package:museum_brawijaya/core/widgets/top_toast_overlay.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

/// Hasil pop up daftar akun.
enum AccountSheetResult {
  /// Pengguna menekan "Tambahkan Akun" -> pemanggil membuka halaman Login / Sign Up.
  addAccount,

  /// Pengguna memilih akun lain dan akun aktif sudah berpindah.
  switched,
}

/// Pop up daftar akun di HP ini (muncul dari bawah ke atas).
/// null = ditutup tanpa memilih apa pun.
Future<AccountSheetResult?> showAccountSheet(BuildContext context) =>
    showBlurSheet<AccountSheetResult>(context, builder: (_) => const _AccountSheet());

const Color _dark = Color(0xFF1F1F1F);
const Color _grey = Color(0xFFAAAAAA);
const Color _sheetBg = Color(0xFFEEEEEE);

class _AccountSheet extends ConsumerStatefulWidget {
  const _AccountSheet();

  @override
  ConsumerState<_AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<_AccountSheet> {
  String? _switchingId; // akun yang sedang dituju (mencegah ketukan ganda)

  Future<void> _choose(AppUser user) async {
    if (_switchingId != null) return;
    setState(() => _switchingId = user.id);
    // Pop up "Beralih Ke <nama>" turun dari atas, jeda 5 detik, naik lagi, BARU akun berpindah.
    await showTopToast(context, '${ref.read(languageProvider).t('toast_switch')} ${user.name}');
    if (!mounted) return;
    await ref.read(authViewModelProvider.notifier).switchTo(user.id);
    if (!mounted) return;
    Navigator.of(context).pop(AccountSheetResult.switched);
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final active = ref.watch(authViewModelProvider);
    final accounts = ref.read(authViewModelProvider.notifier).accounts; // akun aktif paling atas
    final maxList = MediaQuery.of(context).size.height * 0.5;

    return PopScope(
      canPop: _switchingId == null,
      child: BlurSheet(
        color: _sheetBg,
        handleColor: const Color(0xFFC4C4C4),
        canDrag: _switchingId == null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(31, 8, 31, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxList),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final u in accounts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _AccountTile(
                          user: u,
                          isActive: u.id == active?.id,
                          loading: _switchingId == u.id,
                          onTap: u.id == active?.id ? null : () => _choose(u),
                        ),
                      ),
                  ],
                ),
              ),
              _AddTile(label: lc.t('acc_add'), onTap: _switchingId != null ? null : () => Navigator.of(context).pop(AccountSheetResult.addAccount)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.user, required this.isActive, required this.loading, required this.onTap});
  final AppUser user;
  final bool isActive;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final contact = user.email ?? user.phone ?? '';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 28, 8),
          child: Row(
            children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: isActive ? _dark : _grey, shape: BoxShape.circle)),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.dash(size: 12, weight: FontWeight.w700, color: isActive ? Colors.black : const Color(0xFF868686))),
                    const SizedBox(height: 3),
                    Text(contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.dash(size: 11, weight: FontWeight.w500, color: const Color(0xFF868686))),
                  ],
                ),
              ),
              if (loading)
                const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              else if (isActive)
                const Icon(Icons.check_rounded, size: 26, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 17, 28, 17),
          child: Row(
            children: [
              const SizedBox(width: 40, child: Icon(Icons.add_rounded, size: 30, color: Colors.black)),
              const SizedBox(width: 17),
              Expanded(child: Text(label, style: AppTextStyles.dash(size: 12, weight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    );
  }
}
