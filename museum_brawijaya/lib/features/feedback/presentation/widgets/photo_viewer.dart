import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';

/// Penampil foto layar penuh dengan latar blur: foto di tengah, panah kiri / kanan dan angka "1 - 3",
/// serta tombol X untuk menutup. Bila [onDelete] diisi, muncul tombol Hapus (hanya saat mengisi / mengedit ulasan).
Future<void> showFeedbackPhotoViewer(
  BuildContext context, {
  required List<String> photos,
  int initial = 0,
  ValueChanged<String>? onDelete,
  String deleteLabel = 'Hapus',
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'photos',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (ctx, anim, secondary) => Material(
      type: MaterialType.transparency,
      child: _PhotoViewer(
          photos: photos,
          initial: initial,
          onDelete: onDelete,
          deleteLabel: deleteLabel),
    ),
    transitionBuilder: (ctx, anim, secondary, child) {
      final t = Curves.easeOut.transform(anim.value);
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16 * t, sigmaY: 16 * t),
              child: ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.62 * t)),
            ),
          ),
          FadeTransition(
            opacity: anim,
            child: ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
                child: child),
          ),
        ],
      );
    },
  );
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer(
      {required this.photos,
      required this.initial,
      required this.onDelete,
      required this.deleteLabel});
  final List<String> photos;
  final int initial;
  final ValueChanged<String>? onDelete;
  final String deleteLabel;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final List<String> _photos = [...widget.photos];

  /// Perbandingan lebar / tinggi tiap foto (dibaca dari gambarnya) supaya foto tampil utuh, tidak terpotong.
  final Map<String, double> _aspects = {};
  late final PageController _page = PageController(
      initialPage: widget.initial.clamp(0, widget.photos.length - 1));
  late int _index = widget.initial.clamp(0, widget.photos.length - 1);

  @override
  void initState() {
    super.initState();
    for (final p in _photos) {
      final stream = feedbackImageProvider(p).resolve(ImageConfiguration.empty);
      late final ImageStreamListener listener;
      listener = ImageStreamListener((info, _) {
        stream.removeListener(listener);
        if (mounted) {
          setState(() => _aspects[p] = info.image.width / info.image.height);
        }
      }, onError: (_, __) => stream.removeListener(listener));
      stream.addListener(listener);
    }
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _go(int to) {
    if (to < 0 || to >= _photos.length) return;
    _page.animateToPage(to,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic);
  }

  void _delete() {
    final path = _photos[_index];
    widget.onDelete?.call(path);
    setState(() {
      _photos.removeAt(_index);
      if (_index >= _photos.length) _index = _photos.length - 1;
    });
    if (_photos.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    _page.jumpToPage(_index);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Foto tampil dalam ukuran sebenarnya (perbandingan aslinya): selebar layar dikurangi tepi, setinggi
    // yang dibutuhkan, dengan batas tinggi supaya tombol di bawahnya tetap terlihat.
    final maxW = media.size.width - 56;
    final maxH = media.size.height * 0.55;
    final aspect = _aspects[_photos[_index]] ?? 1.0;
    final photoH = (maxW / aspect).clamp(80.0, maxH);
    final size = maxW;
    const arrow = Colors.white;
    return Stack(
      children: [
        Positioned(
          top: MediaQuery.of(context).padding.top + 22,
          right: 28,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
            child: const Padding(
                padding: EdgeInsets.all(8),
                child:
                    Icon(Icons.close_rounded, size: 34, color: Colors.white)),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                width: size,
                height: photoH,
                child: PageView.builder(
                  controller: _page,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _photos.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  // contain: seluruh foto terlihat dengan proporsi aslinya (tidak dipotong)
                  itemBuilder: (_, i) => Image(
                      image: feedbackImageProvider(_photos[i]),
                      fit: BoxFit.contain),
                ),
              ),
              if (widget.onDelete != null) ...[
                const SizedBox(height: 26),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _delete,
                  child: Container(
                    width: size,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(19)),
                    child: Text(widget.deleteLabel,
                        style: AppTextStyles.dash(
                            size: 11, weight: FontWeight.w700, color: kFbRed)),
                  ),
                ),
              ],
              const SizedBox(height: 26),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _go(_index - 1),
                    child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.chevron_left_rounded,
                            size: 30,
                            color: _index > 0
                                ? arrow
                                : arrow.withValues(alpha: 0.3))),
                  ),
                  const SizedBox(width: 18),
                  Text('${_index + 1} - ${_photos.length}',
                      style: AppTextStyles.dash(
                          size: 18,
                          weight: FontWeight.w400,
                          color: Colors.white)),
                  const SizedBox(width: 18),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _go(_index + 1),
                    child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.chevron_right_rounded,
                            size: 30,
                            color: _index < _photos.length - 1
                                ? arrow
                                : arrow.withValues(alpha: 0.3))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
