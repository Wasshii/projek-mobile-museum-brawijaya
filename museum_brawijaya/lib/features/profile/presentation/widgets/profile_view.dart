import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';

const Color _grey = Color(0xFF868686);
const Color _red = Color(0xFFFF0000);

/// Isi tab Profil di dashboard (tanpa tombol kembali; latar abu-abu diatur oleh dashboard).
///
/// Yang bisa diketuk: baris akun (daftar akun), Log Out, Hapus Akun, dan Info Email dan Nomor Telepon, dan Ganti Bahasa.
/// Saklar Verifikasi Dua Langkah juga aktif. Kata Sandi sengaja belum punya aksi (tampilan saja).
/// Peringatan kuning + titik merah muncul selama akun belum aman (belum ada email + nomor HP tertaut,
/// atau Verifikasi Dua Langkah masih mati).
class ProfileView extends ConsumerWidget {
  const ProfileView({
    super.key,
    required this.onAccounts,
    required this.onSecurity,
    required this.onLanguage,
    required this.onTwoStep,
    required this.onLogout,
    required this.onDelete,
  });

  /// Panah di baris nama akun: buka pop up daftar akun.
  final VoidCallback onAccounts;

  /// Baris "Info Email dan Nomor Telepon": buka halaman Keamanan.
  final VoidCallback onSecurity;

  /// Baris "Ganti Bahasa": buka pop up pilihan bahasa.
  final VoidCallback onLanguage;

  /// Saklar "Verifikasi Dua Langkah": true = dihidupkan, false = dimatikan.
  final ValueChanged<bool> onTwoStep;
  final VoidCallback onLogout;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final user = ref.watch(authViewModelProvider);
    // Daftar lewat email -> tampil email; daftar lewat nomor telepon -> tampil nomor telepon.
    final contact = user?.email ?? user?.phone ?? '';
    final linked = user?.email != null && user?.phone != null;
    final twoStep = user?.twoStep ?? false;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(31, 26, 31, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Text(lc.t('prof_title'), style: AppTextStyles.dash(size: 24, weight: FontWeight.w800))),
          const SizedBox(height: 22),
          if (!linked || !twoStep) ...[
            _SecurityBanner(text: lc.t('prof_banner')),
            const SizedBox(height: 22),
          ],

          _Section(lc.t('prof_account')),
          _Card(children: [
            _Row(icon: Icons.person_outline_rounded, title: user?.name ?? '', subtitle: contact, onTap: onAccounts),
            _Row(icon: Icons.logout_rounded, title: lc.t('prof_logout'), onTap: onLogout),
            _Row(icon: Icons.delete_outline_rounded, title: lc.t('prof_delete'), color: _red, onTap: onDelete),
          ]),

          const SizedBox(height: 22),
          _Section(lc.t('prof_security')),
          _Card(children: [
            _Row(icon: Icons.inbox_outlined, title: lc.t('prof_contact_info'), showDot: !linked, onTap: onSecurity),
            _Row(icon: Icons.key_outlined, title: lc.t('prof_password')),
            _Row(
              icon: Icons.shield_outlined,
              title: lc.t('prof_2fa'),
              showDot: !twoStep,
              trailing: _Switch(value: twoStep, onChanged: onTwoStep),
              onTap: () => onTwoStep(!twoStep),
            ),
          ]),

          const SizedBox(height: 22),
          _Section(lc.t('prof_language')),
          _Card(children: [
            _Row(icon: Icons.language_rounded, title: lc.t('prof_change_lang'), onTap: onLanguage),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 2),
        child: Text(text, style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: _grey)),
      );
}

/// Kartu putih membulat berisi beberapa baris yang dipisah garis tipis.
class _Card extends StatelessWidget {
  const _Card({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, indent: 14, endIndent: 14, color: Color(0xFFE6E6E6)),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Satu baris: ikon, judul (+ keterangan kecil), panah. [onTap] null = tidak bisa diketuk.
class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.subtitle, this.color = Colors.black, this.onTap, this.showDot = false, this.trailing});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback? onTap;

  /// Titik merah di pojok ikon (ada yang perlu diamankan).
  final bool showDot;

  /// Pengganti panah di kanan (mis. saklar).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final hasSub = subtitle != null && subtitle!.isNotEmpty;
    final row = Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: subtitle != null ? 14 : 15),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 26, color: color),
                if (showDot) Positioned(left: 1, top: -1, child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: _red, shape: BoxShape.circle))),
              ],
            ),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 12, weight: FontWeight.w700, color: color)),
                if (hasSub) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 11, weight: FontWeight.w500, color: _grey)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? const Icon(Icons.chevron_right_rounded, size: 28, color: Colors.black),
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// Peringatan kuning di atas Profil: akun belum aman.
class _SecurityBanner extends StatelessWidget {
  const _SecurityBanner({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: const Color(0xFFFFD900), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Expanded(child: Text(text, style: AppTextStyles.dash(size: 10, weight: FontWeight.w700, color: Colors.white, height: 1.4))),
          const SizedBox(width: 14),
          const Icon(Icons.warning_amber_rounded, size: 34, color: Colors.white),
        ],
      ),
    );
  }
}

/// Saklar: kosong bergaris hitam saat mati, hijau saat hidup.
class _Switch extends StatelessWidget {
  const _Switch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? const Color(0xFF2BE000) : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: value ? const Color(0xFF2BE000) : Colors.black, width: 2),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: value ? Colors.white : Colors.black, shape: BoxShape.circle),
        ),
      ),
    );
  }
}



