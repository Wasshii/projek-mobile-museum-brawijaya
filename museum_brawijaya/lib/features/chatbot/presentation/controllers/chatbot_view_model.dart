import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/di/app_providers.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';

/// Pertanyaan saran bawaan (dipakai sebelum / bila saran dari server tidak tersedia).
const List<String> kDefaultChatSuggestions = [
  'Dimana toilet berada ?',
  'Tiket telah di bayar namun kode akses tidak bisa digunakan ?',
  'Berapa harga tiket Museum Brawijaya ?',
];

/// Seluruh keadaan halaman Chat AI.
class ChatbotState {
  const ChatbotState({
    this.messages = const [],
    this.isLoading = false,
    this.suggestions = kDefaultChatSuggestions,
    this.input = '',
  });

  final List<ChatMessage> messages;

  /// true = pertanyaan sudah dikirim dan jawaban sedang diproses (animasi bola-bola tampil).
  final bool isLoading;
  final List<String> suggestions;

  /// Isi kolom input.
  final String input;

  /// Belum ada percakapan -> tampil halaman awal (sapaan + saran).
  bool get isHome => messages.isEmpty;
  bool get canSend => input.trim().isNotEmpty;

  ChatbotState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    List<String>? suggestions,
    String? input,
  }) =>
      ChatbotState(
        messages: messages ?? this.messages,
        isLoading: isLoading ?? this.isLoading,
        suggestions: suggestions ?? this.suggestions,
        input: input ?? this.input,
      );
}

/// ViewModel Chat AI (Riverpod `Notifier`, tanpa `BuildContext`).
///
/// SENGAJA tidak `autoDispose`: riwayat percakapan tetap tersimpan selama pengguna berpindah menu / fitur
/// lain lalu kembali ke Chat AI. Riwayat dikosongkan oleh ikon pensil (sesi baru) atau saat akun berganti / keluar.
class ChatbotViewModel extends Notifier<ChatbotState> {
  int _request = 0; // nomor permintaan aktif; jawaban lama (dibatalkan) diabaikan
  int _seq = 0;

  @override
  ChatbotState build() {
    // Ganti akun / Log Out -> percakapan akun sebelumnya tidak boleh terlihat.
    ref.listen<String>(currentUserIdProvider, (prev, next) {
      if (prev != next) _reset();
    });
    Future.microtask(loadSuggestions);
    return const ChatbotState();
  }

  void _reset() {
    _request++;
    state = ChatbotState(suggestions: state.suggestions);
    loadSuggestions();
  }

  Future<void> loadSuggestions() async {
    try {
      final list = await ref.read(chatbotRepositoryProvider).getSuggestions();
      if (list.isNotEmpty) state = state.copyWith(suggestions: list);
    } catch (_) {
      // Saran bawaan tetap dipakai.
    }
  }

  void setInput(String value) {
    if (value == state.input) return;
    state = state.copyWith(input: value);
  }

  /// Mengirim [raw] sebagai pertanyaan (tombol panah ATAU memilih saran).
  Future<void> send(String raw) async {
    final question = raw.trim();
    if (question.isEmpty || state.isLoading) return;
    final id = ++_request;

    state = state.copyWith(
      messages: [...state.messages, ChatMessage(id: 'u${++_seq}', role: ChatRole.user, text: question)],
      isLoading: true,
      input: question, // tetap tampil di kolom input selama menunggu (sesuai desain)
    );

    try {
      final answer = await ref.read(chatbotRepositoryProvider).ask(question);
      if (id != _request) return; // dihentikan / sesi baru
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            id: 'a${++_seq}',
            role: ChatRole.assistant,
            text: answer.text,
            kind: answer.rejected ? ChatMessageKind.rejected : ChatMessageKind.normal,
            suggestions: answer.suggestions,
            question: question,
            faqId: answer.faqId,
          ),
        ],
        isLoading: false,
        input: '',
      );
    } catch (_) {
      if (id != _request) return;
      state = state.copyWith(
        messages: [...state.messages, ChatMessage(id: 'e${++_seq}', role: ChatRole.assistant, text: '', kind: ChatMessageKind.error, question: question)],
        isLoading: false,
        input: '',
      );
    }
  }

  /// Tombol stop: berhenti menunggu jawaban. Isi kolom input dipertahankan.
  void stop() {
    if (!state.isLoading) return;
    _request++;
    state = state.copyWith(isLoading: false);
  }

  /// Ikon pensil: sesi chat baru. Percakapan sebelumnya dihapus, kembali ke halaman awal.
  void newSession() {
    _request++;
    state = ChatbotState(suggestions: state.suggestions);
    loadSuggestions();
  }

  /// Like / dislike. Menekan penilaian yang sama sekali lagi membatalkannya.
  /// Mengembalikan true bila sekarang terpilih (pop up terima kasih ditampilkan).
  bool rate(String messageId, ChatRating target) {
    final index = state.messages.indexWhere((m) => m.id == messageId);
    if (index < 0) return false;
    final message = state.messages[index];
    final next = message.rating == target ? ChatRating.none : target;

    final updated = [...state.messages]..[index] = message.copyWith(rating: next);
    state = state.copyWith(messages: updated);

    if (next != ChatRating.none) {
      // Dikirim tanpa menunggu; kegagalan jaringan tidak mengganggu pengguna.
      ref
          .read(chatbotRepositoryProvider)
          .sendFeedback(rating: next, question: message.question ?? '', answer: message.text, faqId: message.faqId)
          .catchError((_) {});
    }
    return next != ChatRating.none;
  }
}

final chatbotViewModelProvider = NotifierProvider<ChatbotViewModel, ChatbotState>(ChatbotViewModel.new);
