import 'package:flutter/material.dart';

import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_suggestions.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_thinking_dots.dart';

/// Satu "giliran" percakapan: pertanyaan pengguna + jawabannya.
class _Turn {
  _Turn(this.user);
  final ChatMessage user;
  ChatMessage? answer;
}

/// Daftar percakapan.
///
/// - Percakapan dimulai dari ATAS: pertanyaan baru berada di bagian atas area percakapan, animasi bola
///   di bawahnya, lalu berubah halus menjadi jawaban.
/// - Giliran terakhir diberi tinggi minimal setinggi area percakapan. Dengan begitu, saat pertanyaan baru
///   dikirim, halaman menggulir sehingga pertanyaan itu di atas dan percakapan sebelumnya bergeser ke atas,
///   membuka ruang kosong di bawahnya. Pengguna tetap bisa menggulir ke atas untuk melihat semuanya.
/// - Tinggi area mengikuti keyboard, tetapi posisi gulir tidak diubah.
class ChatbotMessageList extends StatelessWidget {
  const ChatbotMessageList({
    super.key,
    required this.messages,
    required this.isLoading,
    required this.controller,
    required this.lastTurnKey,
    required this.errorText,
    required this.onCopy,
    required this.onRate,
    required this.onPick,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final ScrollController controller;

  /// Penanda awal giliran terakhir; halaman memakainya untuk menggulir ke pertanyaan terbaru.
  final GlobalKey lastTurnKey;
  final String errorText;
  final ValueChanged<ChatMessage> onCopy;
  final void Function(ChatMessage message, ChatRating rating) onRate;
  final ValueChanged<String> onPick;

  static const double _turnGap = 40;

  List<_Turn> _turns() {
    final turns = <_Turn>[];
    for (final m in messages) {
      if (m.role == ChatRole.user) {
        turns.add(_Turn(m));
      } else if (turns.isNotEmpty && turns.last.answer == null) {
        turns.last.answer = m;
      }
    }
    return turns;
  }

  @override
  Widget build(BuildContext context) {
    final turns = _turns();
    return LayoutBuilder(
      builder: (context, box) {
        return SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < turns.length; i++)
                _TurnView(
                  key: ValueKey(turns[i].user.id),
                  turn: turns[i],
                  isFirst: i == 0,
                  anchorKey: i == turns.length - 1 ? lastTurnKey : null,
                  gap: i == 0 ? 0 : _turnGap,
                  minHeight: i == turns.length - 1 ? box.maxHeight + (i == 0 ? 0 : _turnGap) : 0,
                  loading: isLoading && i == turns.length - 1 && turns[i].answer == null,
                  showActions: turns[i].answer != null, // ikon salin / like / dislike di SETIAP jawaban AI
                  errorText: errorText,
                  onCopy: onCopy,
                  onRate: onRate,
                  onPick: onPick,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TurnView extends StatelessWidget {
  const _TurnView({
    super.key,
    required this.turn,
    required this.isFirst,
    required this.anchorKey,
    required this.gap,
    required this.minHeight,
    required this.loading,
    required this.showActions,
    required this.errorText,
    required this.onCopy,
    required this.onRate,
    required this.onPick,
  });

  final _Turn turn;
  final bool isFirst;
  final GlobalKey? anchorKey;
  final double gap;
  final double minHeight;
  final bool loading;
  final bool showActions;
  final String errorText;
  final ValueChanged<ChatMessage> onCopy;
  final void Function(ChatMessage message, ChatRating rating) onRate;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: gap),
          SizedBox.shrink(key: anchorKey), // titik yang diselaraskan ke atas area saat menggulir ke pertanyaan baru
          // Pertanyaan pertama bergerak naik dari bawah (dekat form) ke atas percakapan.
          _FadeSlideIn(
            key: ValueKey('q-${turn.user.id}'),
            animate: turn.user.isFresh,
            travel: isFirst ? 240 : 28,
            child: Align(alignment: Alignment.centerRight, child: _UserBubble(text: turn.user.text)),
          ),
          const SizedBox(height: 38),
          _AnswerArea(
            answer: turn.answer,
            loading: loading,
            showActions: showActions,
            errorText: errorText,
            onCopy: onCopy,
            onRate: onRate,
            onPick: onPick,
          ),
        ],
      ),
    );
  }
}

/// Pesan pengguna: gelembung gelap berbentuk pil di kanan.
class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 16),
        decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(25)),
        child: Text(text, style: AppTextStyles.dash(size: 13.5, weight: FontWeight.w500, color: Colors.white)),
      ),
    );
  }
}

/// Area jawaban: animasi bola saat memproses -> berubah halus (memudar + ukuran) menjadi teks jawaban.
class _AnswerArea extends StatelessWidget {
  const _AnswerArea({
    required this.answer,
    required this.loading,
    required this.showActions,
    required this.errorText,
    required this.onCopy,
    required this.onRate,
    required this.onPick,
  });

  final ChatMessage? answer;
  final bool loading;
  final bool showActions;
  final String errorText;
  final ValueChanged<ChatMessage> onCopy;
  final void Function(ChatMessage message, ChatRating rating) onRate;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (answer != null) {
      content = _AssistantBlock(
        key: ValueKey('a-${answer!.id}'),
        message: answer!,
        showActions: showActions,
        errorText: errorText,
        onCopy: onCopy,
        onRate: onRate,
        onPick: onPick,
      );
    } else if (loading) {
      content = const Align(key: ValueKey('dots'), alignment: Alignment.centerLeft, child: ChatbotThinkingDots());
    } else {
      content = const SizedBox(key: ValueKey('none'), width: double.infinity);
    }

    return SizedBox(
      width: double.infinity,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topLeft,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, if (current != null) current],
          ),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(anim), child: child),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Jawaban AI: teks polos putih + ikon salin / like / dislike, atau saran pertanyaan bila ditolak.
class _AssistantBlock extends StatelessWidget {
  const _AssistantBlock({
    super.key,
    required this.message,
    required this.showActions,
    required this.errorText,
    required this.onCopy,
    required this.onRate,
    required this.onPick,
  });

  final ChatMessage message;
  final bool showActions;
  final String errorText;
  final ValueChanged<ChatMessage> onCopy;
  final void Function(ChatMessage message, ChatRating rating) onRate;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.dash(size: 13, weight: FontWeight.w500, color: Colors.white).copyWith(height: 1.35);
    switch (message.kind) {
      case ChatMessageKind.error:
        return Text(errorText, style: style.copyWith(color: Colors.white70));
      case ChatMessageKind.rejected:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.text, style: style),
            const SizedBox(height: 16),
            ChatbotSuggestions(items: message.suggestions, onPick: onPick, padding: EdgeInsets.zero),
          ],
        );
      case ChatMessageKind.normal:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message.text, style: style),
            if (showActions) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  _ActionIcon(icon: Icons.content_copy_outlined, onTap: () => onCopy(message)),
                  _ActionIcon(
                    icon: message.rating == ChatRating.like ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
                    selected: message.rating == ChatRating.like,
                    onTap: () => onRate(message, ChatRating.like),
                  ),
                  _ActionIcon(
                    icon: message.rating == ChatRating.dislike ? Icons.thumb_down_alt : Icons.thumb_down_alt_outlined,
                    selected: message.rating == ChatRating.dislike,
                    onTap: () => onRate(message, ChatRating.dislike),
                  ),
                ],
              ),
            ],
          ],
        );
    }
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.onTap, this.selected = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedScale(
            scale: selected ? 1.12 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Muncul dengan memudar + bergerak naik dari bawah sejauh [travel] piksel, SEKALI saat pesan baru dibuat
/// (bukan saat daftar digulir). Hanya opacity & translate, ringan untuk GPU.
class _FadeSlideIn extends StatefulWidget {
  const _FadeSlideIn({super.key, required this.animate, required this.travel, required this.child});
  final bool animate;
  final double travel;
  final Widget child;

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.travel > 100 ? 520 : 340));
  late final CurvedAnimation _move = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final CurvedAnimation _fade = CurvedAnimation(parent: _c, curve: const Interval(0, 0.6, curve: Curves.easeOut));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _fade.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(offset: Offset(0, (1 - _move.value) * widget.travel), child: child),
      ),
    );
  }
}
