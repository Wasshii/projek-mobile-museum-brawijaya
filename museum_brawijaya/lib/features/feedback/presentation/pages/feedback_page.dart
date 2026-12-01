import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/feedback_view_model.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_closed_view.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_form_view.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_submitted_view.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/photo_viewer.dart';

/// Fitur Feedback (kode akses sudah diperiksa di dashboard sebelum halaman ini terbuka):
///  - belum mengirim hari ini  -> form (ulasan + foto) -> Kirim -> pop up "Terkirim" 3 detik -> halaman terkirim
///  - sudah mengirim, belum dibalas -> halaman terkirim (Edit / Back); balasan admin dipantau, begitu ada
///    tampilan berpindah otomatis ke "Until tomorrow!"
///  - sudah dibalas -> "Until tomorrow!" (hanya 1x per hari per akun)
/// Semua aturan ada di [FeedbackViewModel]; halaman ini hanya tampilan.
class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final _picker = ImagePicker();
  bool _sending = false;

  FeedbackViewModel get _vm => ref.read(feedbackViewModelProvider.notifier);

  void _back() {
    // Keyboard sedang terbuka: tombol kembali menutup keyboard dulu, bukan meninggalkan halaman
    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      FocusScope.of(context).unfocus();
      return;
    }
    final s = ref.read(feedbackViewModelProvider);
    if (s.stage == FeedbackStage.form && s.editing) {
      _vm.cancelEdit(); // batal mengedit: kembali ke halaman terkirim
    } else {
      context.go(AppRoutes.dashboard); // posisi dashboard tidak di-reset
    }
  }

  Future<void> _send(String text) async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final ok = await _vm.submit(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) unawaited(showBlurNotice(context, ref.read(languageProvider).t('fb_sent_notice'))); // 3 detik, ketuk = lewati
  }

  // ---------- foto ----------
  /// Pilihan sumber foto memakai fitur bawaan HP: galeri atau kamera.
  Future<void> _choosePhotoSource() async {
    final lc = ref.read(languageProvider);
    FocusScope.of(context).unfocus();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: Colors.black),
                title: Text(lc.t('fb_pick_gallery'), style: AppTextStyles.dash(size: 16, weight: FontWeight.w600)),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: Colors.black),
                title: Text(lc.t('fb_pick_camera'), style: AppTextStyles.dash(size: 16, weight: FontWeight.w600)),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;
    await _pick(source);
  }

  Future<void> _pick(ImageSource source) async {
    final remaining = FeedbackViewModel.maxPhotos - ref.read(feedbackViewModelProvider).photos.length;
    if (remaining <= 0) return;
    try {
      final List<XFile> files;
      if (source == ImageSource.camera || remaining == 1) {
        final f = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 1600);
        files = f == null ? const [] : [f];
      } else {
        files = await _picker.pickMultiImage(imageQuality: 85, maxWidth: 1600, limit: remaining);
      }
      if (!mounted) return;
      _vm.addPhotos(files.map((f) => f.path).toList());
    } on Exception {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(languageProvider).t('fb_photo_failed'))));
    }
  }

  /// Penampil foto: di form boleh menghapus; di halaman terkirim hanya melihat.
  void _openPhotos({required List<String> photos, required bool canDelete}) {
    if (photos.isEmpty) return;
    final lc = ref.read(languageProvider);
    unawaited(showFeedbackPhotoViewer(
      context,
      photos: photos,
      onDelete: canDelete ? _vm.removePhoto : null,
      deleteLabel: lc.t('fb_delete'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final vm = ref.watch(feedbackViewModelProvider);

    final Widget body = switch (vm.stage) {
      FeedbackStage.loading => const SizedBox.expand(key: ValueKey('loading')),
      FeedbackStage.form => FeedbackFormView(
          key: ValueKey('form-${vm.formRevision}'),
          lc: lc,
          initialText: vm.initialReview,
          photos: vm.photos,
          sending: _sending,
          errorText: vm.errorText ?? (vm.errorKey != null ? lc.t(vm.errorKey!) : null),
          onAddPhoto: _choosePhotoSource,
          onOpenPhotos: () => _openPhotos(photos: vm.photos, canDelete: true),
          onSend: _send,
        ),
      FeedbackStage.submitted => FeedbackSubmittedView(
          key: const ValueKey('submitted'),
          lc: lc,
          entry: vm.today!,
          onEdit: _vm.startEdit,
          onBack: () => context.go(AppRoutes.dashboard),
          onOpenPhotos: () => _openPhotos(photos: vm.today!.photos, canDelete: false),
        ),
      FeedbackStage.closed => FeedbackClosedView(key: const ValueKey('closed'), lc: lc, onBack: () => context.go(AppRoutes.dashboard)),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: kFbBg,
        body: SafeArea(
          child: Column(
            children: [
              FeedbackHeader(title: lc.t('fb_title'), onBack: _back),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 480),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  // Perpindahan tampilan ala aplikasi modern: memudar + naik sedikit + membesar halus
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(anim),
                      child: ScaleTransition(scale: Tween<double>(begin: 0.97, end: 1).animate(anim), child: child),
                    ),
                  ),
                  child: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
