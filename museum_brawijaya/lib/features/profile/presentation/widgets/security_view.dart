import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/profile/domain/phone_format.dart';

const Color _grey = Color(0xFF868686);
const Color _red = Color(0xFFFF0000);
const Color _yellow = Color(0xFFFFD900);

/// Profil > Info Email dan Nomor Telepon (halaman "Keamanan", tampil di dalam tab Profil).
///
/// Akun yang daftar dengan email -> email sudah terisi, nomor telepon bisa dihubungkan; dan sebaliknya.
/// Peringatan kuning tampil selama salah satunya belum tertaut.
/// Tombol "Lepas Penautan" dan "Ganti Penautan" baru tampilan (belum ada aksi).
class SecurityView extends ConsumerWidget {
  const SecurityView({super.key, required this.onBack, required this.onLink});

  final VoidCallback onBack;

  /// Dipanggil saat baris merah "Hubungkan ..." diketuk; true = nomor telepon, false = email.
  final void Function(bool isPhone) onLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    final user = ref.watch(authViewModelProvider);
    final email = user?.email;
    final phone = user?.phone;
    final complete = email != null && phone != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(31, 26, 31, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onBack,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 16, top: 6, bottom: 6),
                      child: Icon(Icons.arrow_back_ios_new_rounded, size: 24, color: Colors.black),
                    ),
                  ),
                ),
                Text(lc.t('sec_title'), style: AppTextStyles.dash(size: 24, weight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (!complete) ...[
            const _WarningBanner(),
            const SizedBox(height: 22),
          ],

          _Label(lc.t('sec_email')),
          email != null
              ? _ContactCard(icon: Icons.mail_outline_rounded, text: email)
              : _ContactCard(icon: Icons.mail_outline_rounded, text: lc.t('sec_link_email'), color: _red, onTap: () => onLink(false)),

          const SizedBox(height: 18),
          _Label(lc.t('sec_phone')),
          phone != null
              ? _ContactCard(icon: Icons.phone_outlined, text: formatPhone(phone))
              : _ContactCard(icon: Icons.phone_outlined, text: lc.t('sec_link_phone'), color: _red, onTap: () => onLink(true)),

          // Dua tombol ini sengaja belum punya aksi (dikerjakan di tahap berikutnya)
          const SizedBox(height: 14),
          _ContactCard(text: lc.t('sec_unlink')),
          const SizedBox(height: 14),
          _ContactCard(text: lc.t('sec_change')),
        ],
      ),
    );
  }
}

class _WarningBanner extends ConsumerWidget {
  const _WarningBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lc = ref.watch(languageProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: _yellow, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Expanded(
            child: Text(lc.t('sec_warning'), style: AppTextStyles.dash(size: 11, weight: FontWeight.w700, color: Colors.white, height: 1.4)),
          ),
          const SizedBox(width: 16),
          const Icon(Icons.warning_amber_rounded, size: 36, color: Colors.white),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: _grey)),
      );
}

/// Kartu putih satu baris. [onTap] null = tidak bisa diketuk. [icon] null = tanpa ikon (tombol teks).
class _ContactCard extends StatelessWidget {
  const _ContactCard({this.icon, required this.text, this.color = Colors.black, this.onTap});
  final IconData? icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      child: Row(
        children: [
          SizedBox(width: 32, child: icon == null ? null : Icon(icon, size: 26, color: color)),
          SizedBox(width: icon == null ? 8 : 25),
          Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.dash(size: 12, weight: FontWeight.w700, color: color))),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, size: 28, color: Colors.black),
        ],
      ),
    );
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}
