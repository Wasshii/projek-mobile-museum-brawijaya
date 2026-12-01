import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/widgets/app_bottom_nav.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/controllers/chatbot_view_model.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_greeting.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_input_bar.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_messages.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_suggestions.dart';

/// Isi tab Chat AI di dashboard: halaman awal (sapaan + saran) lalu percakapan.
///
/// Halaman ini hanya isi. Latar gradien, bar bawah, tombol menu (side bar), dan menu samping dimiliki
/// DashboardPage, jadi semuanya tetap diam saat berpindah antar tab; yang berganti hanya isinya.
///
/// Dipasang memenuhi layar (koordinat layar), sehingga sapaan SELALU di posisi tetap (tidak bergeser /
/// menyempit saat keyboard muncul), dan form input berada di atas bar bawah lalu naik mengikuti keyboard.
class ChatbotPage extends ConsumerStatefulWidget {
  const ChatbotPage({super.key, required this.active});

  /// true = tab Chat AI sedang tampil (memutar animasi sapaan setiap kali tab dibuka).
  final bool active;

  @override
  ConsumerState<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends ConsumerState<ChatbotPage> {
  /// Posisi atas sapaan sebagai pecahan tinggi layar (sesuai desain).
  static const double _greetingTop = 0.215;
  static const double _chipsHeight = 172; // perkiraan tinggi 3 pil saran
  static const double _greetingHeight = 175; // perkiraan tinggi sapaan

  // State ephemeral (hanya milik widget ini): controller & focus kolom input, scroll percakapan.
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _lastTurnKey = GlobalKey();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted || _focus.hasFocus == _hasFocus) return;
    setState(() => _hasFocus = _focus.hasFocus);
  }

  ChatbotViewModel get _vm => ref.read(chatbotViewModelProvider.notifier);

  /// Kirim: keyboard ditutup, lalu halaman menggulir agar pertanyaan terbaru berada di atas
  /// (percakapan sebelumnya bergeser ke atas). Posisi gulir TIDAK diubah saat form hanya diketuk.
  void _send(String text) {
    _focus.unfocus();
    unawaited(_vm.send(text));
    _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _lastTurnKey.currentContext;
      if (!mounted || anchor == null) return;
      unawaited(Scrollable.ensureVisible(anchor, alignment: 0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic));
    });
  }

  void _newSession() {
    _focus.unfocus();
    _vm.newSession();
  }

  Future<void> _copy(ChatMessage m) async {
    _focus.unfocus();
    await Clipboard.setData(ClipboardData(text: m.text));
    if (!mounted) return;
    unawaited(showBlurNotice(context, ref.read(languageProvider).t('chat_copied')));
  }

  void _rate(ChatMessage m, ChatRating rating) {
    _focus.unfocus();
    if (_vm.rate(m.id, rating)) {
      unawaited(showBlurNotice(context, ref.read(languageProvider).t('chat_thanks')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final name = ref.watch(currentUserNameProvider); // nama akun yang didaftarkan
    final chat = ref.watch(chatbotViewModelProvider);

    // Isi kolom input mengikuti ViewModel (mis. pertanyaan dari saran, atau dikosongkan setelah dijawab).
    ref.listen<String>(chatbotViewModelProvider.select((s) => s.input), (prev, next) {
      if (_ctrl.text != next) {
        _ctrl.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: next.length));
      }
    });

    final size = MediaQuery.sizeOf(context);
    final insets = MediaQuery.viewInsetsOf(context).bottom; // tinggi keyboard
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final isHome = chat.isHome;

    // --- Form input ---
    // Diam: 31 px di atas bar bawah. Keyboard naik: tetap di atas keyboard (jarak 33 di halaman awal, 17 saat
    // percakapan, sesuai desain). Melebar (margin 19) saat diketuk atau saat sudah ada percakapan.
    final idleBottom = safeBottom + AppBottomNav.height - 12 + 31;
    final inputBottom = math.max(idleBottom, insets + (isHome ? 33.0 : 17.0));
    final sideMargin = (!isHome || _hasFocus) ? 19.0 : 31.0;

    // --- Sapaan: tetap di tempatnya (tidak terpengaruh keyboard); hanya diturunkan batasnya di layar sangat pendek.
    final greetingMax = size.height - idleBottom - ChatbotInputBar.height - 28 - _chipsHeight - _greetingHeight - 8;
    final greetingTop = math.max(safeTop + 90, math.min(size.height * _greetingTop, greetingMax));

    // --- Area percakapan: dari bawah tombol atas sampai 12 px di atas form; posisi gulir tidak berubah saat keyboard.
    final listTop = safeTop + 106;
    final listHeight = math.max(40.0, size.height - listTop - (inputBottom + ChatbotInputBar.height + 12));

    // Saran pertanyaan: hanya di halaman awal dan hilang (blur) saat form diketuk.
    final chipsVisible = isHome && !_hasFocus;

    final hintFocusRaw = lc.t('chat_hint_focus');
    final hintFocus = hintFocusRaw == 'chat_hint_focus' ? 'Silahkan Tanya' : hintFocusRaw;
    final hint = (!isHome && _hasFocus) ? hintFocus : lc.t('chat_hint');

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Stack(
        children: [
          // Sapaan: hanya di halaman awal.
          Positioned(
            left: 32,
            right: 32,
            top: greetingTop,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: isHome ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: ChatbotGreeting(hello: lc.t('chat_hello'), name: name, help: lc.t('chat_help'), play: widget.active && isHome),
              ),
            ),
          ),
          // Percakapan.
          Positioned(
            left: 0,
            right: 0,
            top: listTop,
            height: listHeight,
            child: isHome
                ? const SizedBox.shrink()
                : ChatbotMessageList(
                    messages: chat.messages,
                    isLoading: chat.isLoading,
                    controller: _scroll,
                    lastTurnKey: _lastTurnKey,
                    errorText: lc.t('chat_error'),
                    onCopy: _copy,
                    onRate: _rate,
                    onPick: _send,
                  ),
          ),
          // Ikon sesi chat baru: kotak gelap + ikon edit putih (sama gaya dengan tombol menu).
          Positioned(
            top: safeTop + 24,
            left: 24,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _newSession,
              child: const SizedBox(width: 46, height: 46, child: Center(child: _NewChatIcon())),
            ),
          ),
          // Saran pertanyaan: blur masuk saat form diketuk, blur keluar saat kembali ke tampilan awal.
          Positioned(
            left: 0,
            right: 0,
            bottom: idleBottom + ChatbotInputBar.height + 28,
            child: ChatbotBlurFade(
              visible: chipsVisible,
              child: ChatbotSuggestions(items: chat.suggestions, onPick: _send),
            ),
          ),
          // Form input.
          Positioned(
            left: 0,
            right: 0,
            bottom: inputBottom,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: sideMargin),
              child: ChatbotInputBar(
                controller: _ctrl,
                focusNode: _focus,
                hint: hint,
                canSend: chat.canSend,
                generating: chat.isLoading,
                onChanged: (text) => _vm.setInput(text),
                onSend: () => _send(_ctrl.text),
                onStop: () => _vm.stop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikon percakapan baru: kotak gelap membulat (sama dengan tombol menu) berisi ikon edit putih.
class _NewChatIcon extends StatelessWidget {
  const _NewChatIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(11)),
      child: const Icon(Icons.edit_square, size: 21, color: Colors.white),
    );
  }
}
