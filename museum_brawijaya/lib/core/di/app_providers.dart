import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:museum_brawijaya/core/network/api_client.dart';
import 'package:museum_brawijaya/core/network/api_config.dart';
import 'package:museum_brawijaya/core/session/session_store.dart';
import 'package:museum_brawijaya/features/access/data/datasources/remote_access_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/login_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/remote_auth_data_source.dart';
import 'package:museum_brawijaya/features/presence/data/datasources/dummy_presence_data_source.dart';
import 'package:museum_brawijaya/features/presence/data/datasources/presence_data_source.dart';
import 'package:museum_brawijaya/features/presence/data/datasources/remote_presence_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/order_status_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/remote_ticket_data_source.dart';

import 'package:museum_brawijaya/features/access/data/datasources/access_data_source.dart';
import 'package:museum_brawijaya/features/access/data/datasources/access_grant_store.dart';
import 'package:museum_brawijaya/features/access/data/datasources/dummy_access_data_source.dart';
import 'package:museum_brawijaya/features/access/data/repositories/access_repository_impl.dart';
import 'package:museum_brawijaya/features/access/domain/repositories/access_repository.dart';
import 'package:museum_brawijaya/features/access/domain/usecases/verify_access_code.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/dummy_auth_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/auth_repository.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/register_user.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/submit_contact.dart';
import 'package:museum_brawijaya/features/auth/domain/usecases/verify_code.dart';
import 'package:museum_brawijaya/features/auth/data/datasources/password_reset_data_source.dart';
import 'package:museum_brawijaya/features/auth/data/repositories/password_reset_repository_impl.dart';
import 'package:museum_brawijaya/features/auth/domain/repositories/password_reset_repository.dart';
import 'package:museum_brawijaya/features/account/data/repositories/account_security_repository_impl.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/account_security_repository.dart';
import 'package:museum_brawijaya/features/chatbot/data/datasources/chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/data/datasources/dummy_chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/data/datasources/remote_chatbot_data_source.dart';
import 'package:museum_brawijaya/features/chatbot/data/repositories/chatbot_repository_impl.dart';
import 'package:museum_brawijaya/features/chatbot/domain/repositories/chatbot_repository.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/dummy_feedback_data_source.dart';
import 'package:museum_brawijaya/features/account/data/datasources/account_data_source.dart';
import 'package:museum_brawijaya/features/account/data/datasources/contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/data/datasources/email_change_data_source.dart';
import 'package:museum_brawijaya/features/account/data/datasources/remote_contact_link_data_source.dart';
import 'package:museum_brawijaya/features/account/data/datasources/remote_email_change_data_source.dart';
import 'package:museum_brawijaya/features/account/data/repositories/contact_link_repository_impl.dart';
import 'package:museum_brawijaya/features/account/data/repositories/email_change_repository_impl.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/contact_link_repository.dart';
import 'package:museum_brawijaya/features/account/domain/repositories/email_change_repository.dart';
import 'package:museum_brawijaya/features/account/domain/usecases/confirm_contact_link.dart';
import 'package:museum_brawijaya/features/account/domain/usecases/request_contact_link.dart';
import 'package:museum_brawijaya/features/push/data/datasources/push_data_source.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/data/datasources/remote_feedback_data_source.dart';
import 'package:museum_brawijaya/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:museum_brawijaya/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:museum_brawijaya/features/history/data/datasources/dummy_history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/datasources/history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/datasources/remote_history_data_source.dart';
import 'package:museum_brawijaya/features/history/data/repositories/history_repository_impl.dart';
import 'package:museum_brawijaya/features/history/domain/repositories/history_repository.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/dummy_ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/datasources/ticket_data_source.dart';
import 'package:museum_brawijaya/features/ticket/data/repositories/ticket_repository_impl.dart';
import 'package:museum_brawijaya/features/ticket/domain/repositories/ticket_repository.dart';
import 'package:museum_brawijaya/features/ticket/domain/usecases/create_order.dart';

/// ============ DEPENDENCY INJECTION dengan Riverpod ============
///
/// Setiap `Provider` di bawah = satu objek yang dibuat SEKALI dan dibagikan ke seluruh aplikasi.
/// Objek menerima dependensinya lewat `ref.watch(...)`, tidak membuatnya sendiri.
///
/// Urutan perakitan:   DataSource  ->  Repository (Impl)  ->  UseCase  ->  ViewModel
///
/// CARA MENGHUBUNGKAN KE WEB / DATABASE NANTI:
///   Ganti SATU baris data source, mis.
///       final historyDataSourceProvider = Provider<HistoryDataSource>((ref) => RemoteHistoryDataSource(...));
///   Repository, use case, ViewModel, dan halaman TIDAK perlu diubah.
///
/// CARA MENGGANTI DENGAN OBJEK PALSU SAAT TES:
///   ProviderContainer(overrides: [historyRepositoryProvider.overrideWithValue(FakeHistoryRepository())])

// ---------- 0. Jam & klien jaringan ----------
/// Jam "sekarang". Diganti tes supaya waktu bisa dibekukan.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Semua akun yang tersimpan di HP (diisi main.dart saat aplikasi dibuka); kosong = belum ada.
final initialSessionProvider = Provider<SessionBook>((ref) => SessionBook.empty);

/// Tempat daftar akun disimpan (main.dart mengisinya dengan penyimpanan terenkripsi).
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => ApiConfig.useDummy ? MemorySessionStore() : SecureSessionStore(),
);

/// Klien HTTP ke backend (satu instance; menyimpan token akun yang sedang aktif).
final apiClientProvider =
    Provider<ApiClient>((ref) => ApiClient()..authToken = ref.read(initialSessionProvider).active?.token);

// ---------- 1. Data source ----------
// Akun, pesanan tiket, kode akses, dan status online SUDAH terhubung ke backend.
// Mode dummy (tanpa server):  flutter run --dart-define=USE_DUMMY=true
final authDataSourceProvider = Provider<AuthDataSource>(
  (ref) => ApiConfig.useDummy ? DummyAuthDataSource() : RemoteAuthDataSource(ref.watch(apiClientProvider)),
);
final passwordResetDataSourceProvider = Provider<PasswordResetDataSource>(
  (ref) => ApiConfig.useDummy ? DummyPasswordResetDataSource() : RemotePasswordResetDataSource(ref.watch(apiClientProvider)),
);
final passwordResetRepositoryProvider =
    Provider<PasswordResetRepository>((ref) => PasswordResetRepositoryImpl(ref.watch(passwordResetDataSourceProvider)));
final loginDataSourceProvider = Provider<LoginDataSource>(
  (ref) => ApiConfig.useDummy ? DummyLoginDataSource() : RemoteLoginDataSource(ref.watch(apiClientProvider)),
);
final ticketDataSourceProvider = Provider<TicketDataSource>(
  (ref) => ApiConfig.useDummy ? DummyTicketDataSource() : RemoteTicketDataSource(ref.watch(apiClientProvider)),
);
final orderStatusDataSourceProvider = Provider<OrderStatusDataSource>(
  (ref) => ApiConfig.useDummy ? DummyOrderStatusDataSource() : RemoteOrderStatusDataSource(ref.watch(apiClientProvider)),
);
/// Tempat status "kode akses sudah dimasukkan" disimpan di HP (tetap ada setelah aplikasi ditutup).
final accessGrantStoreProvider = Provider<AccessGrantStore>(
  (ref) => ApiConfig.useDummy ? MemoryAccessGrantStore() : SecureAccessGrantStore(),
);
final accessDataSourceProvider = Provider<AccessDataSource>(
  (ref) => ApiConfig.useDummy
      ? DummyAccessDataSource(ref.watch(ticketDataSourceProvider))
      : RemoteAccessDataSource(ref.watch(apiClientProvider)),
);
final presenceDataSourceProvider = Provider<PresenceDataSource>(
  (ref) => ApiConfig.useDummy ? DummyPresenceDataSource() : RemotePresenceDataSource(ref.watch(apiClientProvider)),
);
final historyDataSourceProvider = Provider<HistoryDataSource>(
  (ref) => ApiConfig.useDummy ? DummyHistoryDataSource() : RemoteHistoryDataSource(ref.watch(apiClientProvider)),
);
// Ulasan (feedback) dan hapus akun: SUDAH terhubung ke backend (mode dummy: --dart-define=USE_DUMMY=true)
final feedbackDataSourceProvider = Provider<FeedbackDataSource>(
  (ref) => ApiConfig.useDummy ? DummyFeedbackDataSource() : RemoteFeedbackDataSource(ref.watch(apiClientProvider)),
);
// Chatbot AI (LLM + RAG di backend; API Key Gemini hanya ada di server). Mode dummy: jawaban kata kunci lokal.
final chatbotDataSourceProvider = Provider<ChatbotDataSource>(
  (ref) => ApiConfig.useDummy ? DummyChatbotDataSource() : RemoteChatbotDataSource(ref.watch(apiClientProvider)),
);
// Notifikasi push: mendaftarkan HP ke server (mode dummy: tidak melakukan apa pun)
final pushDataSourceProvider = Provider<PushDataSource>(
  (ref) => ApiConfig.useDummy ? DummyPushDataSource() : RemotePushDataSource(ref.watch(apiClientProvider)),
);
final accountDataSourceProvider = Provider<AccountDataSource>(
  (ref) => ApiConfig.useDummy ? DummyAccountDataSource() : RemoteAccountDataSource(ref.watch(apiClientProvider)),
);
// Menautkan email / nomor telepon kedua ke akun (Profil > Keamanan).
// SELALU memanggil backend (tidak ikut mode dummy): satu-satunya kode yang benar adalah kode
// yang tampil di terminal backend ([SIMULASI KODE TAUT]). Data dummy hanya dipakai di unit test (override).
final contactLinkDataSourceProvider = Provider<ContactLinkDataSource>(
  (ref) => RemoteContactLinkDataSource(ref.watch(apiClientProvider)),
);

// ---------- 2. Repository (implementasi kontrak di domain) ----------
final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepositoryImpl(ref.watch(authDataSourceProvider)));
final accountSecurityRepositoryProvider =
    Provider<AccountSecurityRepository>((ref) => AccountSecurityRepositoryImpl(ref.watch(accountDataSourceProvider)));
final contactLinkRepositoryProvider = Provider<ContactLinkRepository>(
    (ref) => ContactLinkRepositoryImpl(ref.watch(contactLinkDataSourceProvider)));

// Ganti email penautan (kode verifikasi dikirim server lewat Brevo; tidak ada versi dummy).
final emailChangeDataSourceProvider = Provider<EmailChangeDataSource>((ref) => RemoteEmailChangeDataSource(ref.watch(apiClientProvider)));
final emailChangeRepositoryProvider =
    Provider<EmailChangeRepository>((ref) => EmailChangeRepositoryImpl(ref.watch(emailChangeDataSourceProvider)));
final ticketRepositoryProvider =
    Provider<TicketRepository>((ref) => TicketRepositoryImpl(ref.watch(ticketDataSourceProvider)));
final accessRepositoryProvider =
    Provider<AccessRepository>((ref) => AccessRepositoryImpl(ref.watch(accessDataSourceProvider), ref.watch(accessGrantStoreProvider)));
final historyRepositoryProvider =
    Provider<HistoryRepository>((ref) => HistoryRepositoryImpl(ref.watch(historyDataSourceProvider)));
final feedbackRepositoryProvider =
    Provider<FeedbackRepository>((ref) => FeedbackRepositoryImpl(ref.watch(feedbackDataSourceProvider)));
final chatbotRepositoryProvider =
    Provider<ChatbotRepository>((ref) => ChatbotRepositoryImpl(ref.watch(chatbotDataSourceProvider)));

// ---------- 3. Use case (aturan bisnis, domain) ----------
final submitContactProvider = Provider<SubmitContact>((ref) => SubmitContact(ref.watch(authRepositoryProvider)));
final verifyCodeProvider = Provider<VerifyCode>((ref) => VerifyCode(ref.watch(authRepositoryProvider)));
final registerUserProvider = Provider<RegisterUser>((ref) => RegisterUser(ref.watch(authRepositoryProvider)));
final requestContactLinkProvider =
    Provider<RequestContactLink>((ref) => RequestContactLink(ref.watch(contactLinkRepositoryProvider)));
final confirmContactLinkProvider =
    Provider<ConfirmContactLink>((ref) => ConfirmContactLink(ref.watch(contactLinkRepositoryProvider)));
final verifyAccessCodeProvider =
    Provider<VerifyAccessCode>((ref) => VerifyAccessCode(ref.watch(accessRepositoryProvider)));
final createOrderProvider = Provider<CreateOrder>((ref) => CreateOrder(ref.watch(ticketRepositoryProvider)));

// ViewModel (Notifier) berada di features/*/presentation/controllers, masing-masing dengan provider-nya.
