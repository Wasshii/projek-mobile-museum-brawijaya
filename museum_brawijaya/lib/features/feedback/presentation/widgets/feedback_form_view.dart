import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/feedback/presentation/controllers/feedback_view_model.dart';
import 'package:museum_brawijaya/features/feedback/presentation/widgets/feedback_widgets.dart';

/// Form ulasan (kartu ulasan + kartu foto + tombol Kirim). Dipakai untuk ulasan baru dan untuk Edit.
class FeedbackFormView extends StatefulWidget {
  const FeedbackFormView({
    super.key,
    required this.lc,
    required this.initialText,
    required this.photos,
    required this.sending,
    required this.errorText,
    required this.onAddPhoto,
    required this.onOpenPhotos,
    required this.onSend,
  });

  final AppLocalizer lc;
  final String initialText;
  final List<String> photos;
  final bool sending;
  final String? errorText;
  final VoidCallback onAddPhoto;
  final VoidCallback onOpenPhotos;
  final ValueChanged<String> onSend;

  @override
  State<FeedbackFormView> createState() => _FeedbackFormViewState();
}

class _FeedbackFormViewState extends State<FeedbackFormView> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initialText);
  final _focus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _focus.addListener(
        () => setState(() {})); // garis tepi kartu menyala saat kolom aktif
    _ctrl.addListener(() => setState(() {})); // angka 0 / 200 mengikuti isi
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lc = widget.lc;
    final length = _ctrl.text.length;
    final full = length >= FeedbackViewModel.maxReviewLength;
    final canAdd = widget.photos.length < FeedbackViewModel.maxPhotos;

    // Ukuran kartu ulasan tetap (dihitung dari tinggi layar, bukan dari ruang yang tersisa). Saat keyboard
    // muncul, bagian bawah tertutup keyboard dan halaman bisa ditarik (digulir) untuk melihatnya;
    // kartu TIDAK mengecil.
    final media = MediaQuery.of(context);
    final reviewH = (media.size.height - media.padding.vertical - 72 - 342)
        .clamp(260.0, 440.0);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(36, 28, 36, 0),
      child: Column(
        children: [
          SizedBox(
            height: reviewH,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _focus.requestFocus,
              child: FeedbackCard(
                borderColor: _focus.hasFocus ? const Color(0xFFDCDCDC) : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lc.t('fb_review_title'),
                        style: AppTextStyles.dash(
                            size: 16, weight: FontWeight.w500)),
                    const SizedBox(height: 22),
                    Expanded(
                      child: ScrollbarTheme(
                        data: const ScrollbarThemeData(
                          thumbColor: WidgetStatePropertyAll(Color(0xFFE6E6E6)),
                          thickness: WidgetStatePropertyAll(6),
                          radius: Radius.circular(3),
                        ),
                        child: Scrollbar(
                          controller: _scroll,
                          thumbVisibility: length > 150,
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            scrollController: _scroll,
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            cursorColor: Colors.black,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(
                                  FeedbackViewModel.maxReviewLength)
                            ],
                            style: AppTextStyles.dash(
                                size: 12,
                                weight: FontWeight.w400,
                                color: kFbGrey,
                                height: 1.45),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: lc.t('fb_review_hint'),
                              hintStyle: AppTextStyles.dash(
                                  size: 11,
                                  weight: FontWeight.w400,
                                  color: kFbGrey),
                              contentPadding: const EdgeInsets.only(right: 22),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTextStyles.dash(
                            size: 11,
                            weight: FontWeight.w500,
                            color: full ? kFbRed : Colors.black),
                        child: Text(
                            '$length / ${FeedbackViewModel.maxReviewLength}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(widget.errorText!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.dash(
                      size: 12, weight: FontWeight.w500, color: kFbRed)),
            ),
          const SizedBox(height: 22),
          // ---------- kartu foto ----------
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: Stack(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(30, 30, 30, 22),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text(lc.t('fb_add_photo'),
                                  style: AppTextStyles.dash(
                                      size: 17,
                                      weight: FontWeight.w500,
                                      height: 1.25))),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: canAdd ? widget.onAddPhoto : null,
                            child: AnimatedOpacity(
                              opacity: canAdd ? 1 : 0.45,
                              duration: const Duration(milliseconds: 200),
                              child: Container(
                                width: 66,
                                height: 66,
                                decoration: BoxDecoration(
                                    color: kFbGreen,
                                    borderRadius: BorderRadius.circular(20)),
                                child: const Icon(Icons.add_rounded,
                                    size: 28, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FeedbackPhotoStrip(
                          photos: widget.photos, onTap: widget.onOpenPhotos),
                      if (widget.photos.isEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text('0 / ${FeedbackViewModel.maxPhotos}',
                              style: AppTextStyles.dash(
                                  size: 18,
                                  weight: FontWeight.w400,
                                  color: kFbGrey)),
                        ),
                    ],
                  ),
                ),
                // pudar halus di bawah kartu
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 36,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                            Colors.white.withValues(alpha: 0),
                            kFbBg.withValues(alpha: 0.55)
                          ])),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: FeedbackPillButton(
                label: lc.t('fb_send'),
                loading: widget.sending,
                onTap: () => widget.onSend(_ctrl.text)),
          ),
          const SizedBox(height: 26),
        ],
      ),
    );
  }
}
