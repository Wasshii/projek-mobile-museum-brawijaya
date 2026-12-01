import 'package:museum_brawijaya/features/chatbot/data/datasources/chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_answer.dart';
import 'package:museum_brawijaya/features/chatbot/domain/entities/chat_message.dart';

/// Chatbot tanpa server (mode `--dart-define=USE_DUMMY=true`): mencocokkan kata kunci sederhana.
/// Hanya untuk mencoba tampilan; jawaban asli datang dari backend (LLM + RAG).
class DummyChatbotDataSource implements ChatbotDataSource {
  static const _faq = <(List<String>, String)>[
    (['harga', 'tiket'], 'Tiket masuk Museum Brawijaya Rp10.000 per orang. Untuk tiket Guide ada biaya tambahan pemandu Rp50.000 per transaksi.'),
    (['toilet'], 'Museum Brawijaya menyediakan toilet untuk pengunjung. Untuk letak persisnya, silakan tanyakan kepada petugas.'),
    (['kode', 'akses'], 'Kode akses berlaku sampai pukul 23.59 pada hari yang sama dan dapat dipakai setelah pembayaran berhasil.'),
    (['lokasi'], 'Museum Brawijaya berada di Jalan Ijen No. 25A, Gading Kasri, Klojen, Kota Malang.'),
    (['jam', 'buka'], 'Museum Brawijaya buka setiap hari mulai pukul 08.00 WIB. Mohon pastikan jam tutup kepada petugas loket.'),
  ];

  static const _suggestions = [
    'Dimana toilet berada ?',
    'Tiket telah di bayar namun kode akses tidak bisa digunakan ?',
    'Berapa harga tiket Museum Brawijaya ?',
  ];

  @override
  Future<ChatAnswer> ask(String question) async {
    await Future<void>.delayed(const Duration(milliseconds: 1600)); // meniru waktu berpikir AI
    final q = question.toLowerCase();
    for (final (keys, answer) in _faq) {
      if (keys.every(q.contains)) return ChatAnswer(text: answer, rejected: false);
    }
    return const ChatAnswer(
      text: 'Maaf, saya belum dapat menjawab pertanyaan tersebut. Saya hanya bisa membantu informasi umum seputar Museum Brawijaya. '
          'Mungkin pertanyaan berikut dapat membantu:',
      rejected: true,
      suggestions: _suggestions,
    );
  }

  @override
  Future<List<String>> getSuggestions() async => _suggestions;

  @override
  Future<void> sendFeedback({required ChatRating rating, required String question, required String answer, int? faqId}) async {}
}
