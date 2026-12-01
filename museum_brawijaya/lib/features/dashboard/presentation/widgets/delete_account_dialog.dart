import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_sheet.dart';

/// Peringatan hapus akun: sheet MERAH yang naik dari bawah. Bisa ditutup dengan menggeser
/// garis pegangan di atas ikon sampah ke bawah.
///
/// Mengembalikan true bila akun SUDAH terhapus di server (setelah itu pemanggil melakukan
/// logout dan kembali ke pilihan Login / Sign Up).
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final ok = await showBlurSheet<bool>(context, builder: (_) => const _DeleteAccountSheet());
  return ok ?? false;
}

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  /// Tombol Hapus Akun baru bisa diklik setelah hitung mundur ini selesai (detik).
  static const int waitSeconds = 5;

  int _left = waitSeconds;
  Timer? _timer;
  bool _busy = false;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_busy || _left > 0) return;
    setState(() {
      _busy = true;
      _errorKey = null;
    });
    try {
      await ref.read(accountDataSourceProvider).deleteAccount();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorKey = e.statusCode == 0 ? 'login_network' : 'error_generic';
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorKey = 'error_generic';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final waiting = _left > 0;
    final label = lc.t('del_sheet_btn');

    return PopScope(
      canPop: !_busy,
      child: BlurSheet(
        color: const Color(0xFFFF0000),
        handleColor: Colors.white,
        radius: 60,
        canDrag: !_busy,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(41, 16, 41, 31),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete_outline_rounded, size: 88, color: Colors.white),
              const SizedBox(height: 28),
              Text(
                lc.t('del_sheet_title'),
                textAlign: TextAlign.center,
                style: AppTextStyles.dash(size: 18, weight: FontWeight.w700, color: Colors.white, height: 1.5),
              ),
              if (_errorKey != null) ...[
                const SizedBox(height: 12),
                Text(lc.t(_errorKey!),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.dash(size: 13, weight: FontWeight.w500, color: Colors.white)),
              ],
              const SizedBox(height: 32),
              // Hitung mundur: "( 5 ) Hapus Akun" ... "( 1 ) Hapus Akun", lalu "Hapus Akun" (bisa diklik)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: (waiting || _busy) ? null : _delete,
                child: AnimatedOpacity(
                  opacity: waiting ? 0.6 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    height: 56,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                    child: _busy
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFFFF0000)))
                        : Text(
                            waiting ? '( $_left ) $label' : label,
                            style: AppTextStyles.dash(size: 15, weight: FontWeight.w700, color: const Color(0xFFFF0000)),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
