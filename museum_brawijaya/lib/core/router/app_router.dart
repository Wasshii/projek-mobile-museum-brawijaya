import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/widgets/next_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/forgot_verify_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/login_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/new_password_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/login_verify_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/password_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/register_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/signup_name_page.dart';
import 'package:museum_brawijaya/features/auth/presentation/pages/verify_page.dart';
import 'package:museum_brawijaya/features/dashboard/presentation/pages/dashboard_page.dart';

// --- IMPORT YANG DIMAKSUD DI GAMBAR (SUDAH LENGKAP) ---
import 'package:museum_brawijaya/features/profile/presentation/pages/account_detail_page.dart';
import 'package:museum_brawijaya/features/profile/presentation/pages/change_email_code_page.dart';
import 'package:museum_brawijaya/features/profile/presentation/pages/change_email_confirm_page.dart';
import 'package:museum_brawijaya/features/profile/presentation/pages/change_email_new_page.dart';
// ------------------------------------------------------

import 'package:museum_brawijaya/features/feedback/domain/entities/feedback_entry.dart';
import 'package:museum_brawijaya/features/feedback/presentation/pages/feedback_page.dart';
import 'package:museum_brawijaya/features/feedback/presentation/pages/review_detail_page.dart';
import 'package:museum_brawijaya/features/feedback/presentation/pages/reviews_page.dart';
import 'package:museum_brawijaya/features/history/domain/entities/history_item.dart';
import 'package:museum_brawijaya/features/history/presentation/pages/collection_page.dart';
import 'package:museum_brawijaya/features/history/presentation/pages/history_detail_page.dart';
import 'package:museum_brawijaya/features/history/presentation/pages/history_page.dart';
import 'package:museum_brawijaya/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:museum_brawijaya/features/onboarding/presentation/pages/splash_page.dart';
import 'package:museum_brawijaya/features/ticket/domain/entities/order.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/booking_page.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/orders_page.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/payment_page.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/ticket_details_page.dart';
import 'package:museum_brawijaya/features/ticket/presentation/pages/ticket_history_page.dart';


/// Semua alamat (path) halaman di satu tempat.
///
/// Halaman yang "ditumpuk" ditulis BERSARANG, mis. `/dashboard/orders/booking`:
/// membuka alamat itu membuat tumpukan [Dashboard, Orders, Booking], sehingga
///   - tombol kembali (`context.pop()`) otomatis kembali ke halaman di bawahnya,
///   - "kembali ke Pesanan"  = `context.go(AppRoutes.orders)`,
///   - "kembali ke Dashboard" = `context.go(AppRoutes.dashboard)`.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';

  // Pendaftaran (di atas Onboarding)
  static const signUpName = '/onboarding/signup';
  static const signUpContact = '/onboarding/signup/contact';
  static const signUpVerify = '/onboarding/signup/contact/verify';
  static const signUpPassword = '/onboarding/signup/contact/verify/password';

  // Login (di atas Onboarding)
  static const login = '/onboarding/login';
  static const loginVerify = '/onboarding/login/verify';

  // Dashboard dan turunannya
  static const dashboard = '/dashboard';
  static const orders = '/dashboard/orders';
  static const booking = '/dashboard/orders/booking';
  static const payment = '/dashboard/orders/booking/payment'; // extra: Order
  static const bookingGuide = '/dashboard/orders/booking-guide';
  static const paymentGuide =
      '/dashboard/orders/booking-guide/payment'; // extra: Order
  static const history = '/dashboard/history';
  static const historyDetail =
      '/dashboard/history/detail'; // extra: HistoryItem
  static const collection = '/dashboard/collection';
  static const collectionDetail =
      '/dashboard/collection/detail'; // extra: HistoryItem
  static const feedback = '/dashboard/feedback';

  // Detail Data Akun (halaman Keamanan) dan alur Ganti Penautan email: kode email lama -> email baru -> kode email baru -> konfirmasi
  static const accountDetail = '/dashboard/account-detail';
  static const changeEmailOld = '/dashboard/account-detail/change-old';
  static const changeEmailNew = '/dashboard/account-detail/change-old/new';
  static const changeEmailVerify =
      '/dashboard/account-detail/change-old/new/verify';
  static const changeEmailConfirm =
      '/dashboard/account-detail/change-old/new/verify/confirm';
  static const reviews = '/dashboard/reviews';
  static const reviewDetail =
      '/dashboard/reviews/detail'; // extra: FeedbackEntry
  static const ticketHistory = '/dashboard/ticket-history';
  static const ticketHistoryDetail =
      '/dashboard/ticket-history/detail'; // extra: Order

  /// Halaman placeholder (Login, Tiket Pemandu, Floor Plan). Dibuka dengan `context.push`.
  static const comingSoon = '/coming-soon';

  /// Onboarding langsung ke halaman pilihan Login / Sign Up (setelah Log Out).
  static const onboardingChooser = '/onboarding?page=2';

  /// Nilai `extra` untuk [onboardingChooser]: akun baru saja dihapus -> tampilkan pop up
  /// "Akun Telah Dihapus" dari atas selama 5 detik.
  static const accountDeletedNotice = 'account_deleted';

  /// Nilai `extra` untuk [onboardingChooser]: dibuka dari "Tambahkan Akun" di Profil
  /// (akun lama masih masuk, jadi tombol kembali harus mengarah ke Profil).
  static const addAccountFlow = 'add_account';

  /// Nilai `extra` untuk [dashboard]: buka langsung tab Profil (mis. batal dari "Tambahkan Akun").
  static const openProfileTab = 'open_profile';

  /// Nilai `extra` untuk [dashboard]: password baru berhasil disimpan -> buka tab Profil + pop up "Password Berhasil Di Rubah".
  static const passwordChangedFlow = 'password_changed';

  static const forgotVerify =
      '/forgot-verify'; // lupa password: kode dari email
  static const newPassword = '/new-password'; // lupa password: password baru
}

/// Perpindahan halaman maju / mundur ala aplikasi modern (gaya iOS):
///  - halaman baru meluncur dari kanan dengan lengkung halus,
///  - halaman di bawahnya ikut bergeser pelan ke kiri (parallax) dan meredup,
///  - saat kembali, geraknya dibalik.
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 360),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final enter = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic);
        final exit = CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic);
        return SlideTransition(
          // halaman ini bergeser ke kiri saat ada halaman lain menimpanya
          position:
              Tween<Offset>(begin: Offset.zero, end: const Offset(-0.24, 0))
                  .animate(exit),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0.82).animate(exit),
            child: SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                      .animate(enter),
              child: DecoratedBox(
                // bayangan tipis di tepi kiri halaman yang masuk
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black
                            .withValues(alpha: 0.14 * (1 - enter.value)),
                        blurRadius: 24,
                        offset: const Offset(-6, 0))
                  ],
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );

/// Perpindahan ke halaman detail (benda sejarah): memudar + membesar halus, sementara foto benda
/// terbang dari daftar ke detail lewat Hero. Halaman di bawahnya memudar pelan.
CustomTransitionPage<void> _detailPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 460),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final enter = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: enter,
          child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(enter),
              child: child),
        );
      },
    );

/// Berpindah menu dari menu samping: LANGSUNG, tanpa slide / fade / animasi apa pun (masuk maupun kembali).
/// Dipakai hanya oleh Ticket History, Koleksi, dan Ulasan; halaman lain tetap memakai transisinya sendiri.
NoTransitionPage<void> _instantPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// Perpindahan halaman: fade pelan (Splash -> Onboarding).
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 600),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );

/// Router aplikasi. Dibuat lewat provider supaya bisa diganti saat tes.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadePage(state, const SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) {
          final page =
              int.tryParse(state.uri.queryParameters['page'] ?? '') ?? 0;
          return _fadePage(
            state,
            OnboardingPage(
              initialPage: page,
              accountDeleted: state.extra == AppRoutes.accountDeletedNotice,
              addAccount: state.extra == AppRoutes.addAccountFlow,
            ),
          );
        },
        routes: [
          GoRoute(
            path: 'login',
            pageBuilder: (context, state) =>
                _slidePage(state, const LoginPage()),
            routes: [
              GoRoute(
                path: 'verify',
                pageBuilder: (context, state) =>
                    _slidePage(state, const LoginVerifyPage()),
              ),
            ],
          ),
          GoRoute(
            path: 'signup',
            pageBuilder: (context, state) =>
                _slidePage(state, const SignUpNamePage()),
            routes: [
              GoRoute(
                path: 'contact',
                pageBuilder: (context, state) =>
                    _slidePage(state, const RegisterPage()),
                routes: [
                  GoRoute(
                    path: 'verify',
                    pageBuilder: (context, state) =>
                        _slidePage(state, const VerifyPage()),
                    routes: [
                      GoRoute(
                        path: 'password',
                        pageBuilder: (context, state) =>
                            _slidePage(state, const PasswordPage()),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.forgotVerify,
        pageBuilder: (context, state) =>
            _slidePage(state, const ForgotVerifyPage()),
      ),
      GoRoute(
        path: AppRoutes.newPassword,
        pageBuilder: (context, state) =>
            _slidePage(state, const NewPasswordPage()),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        pageBuilder: (context, state) => _slidePage(
            state,
            DashboardPage(
              showInfo: state.extra == true,
              showPasswordNotice: state.extra == AppRoutes.passwordChangedFlow,
              initialTab: (state.extra == AppRoutes.openProfileTab ||
                      state.extra == AppRoutes.passwordChangedFlow)
                  ? 1
                  : 0,
            )),
        routes: [
          GoRoute(
            path: 'orders',
            pageBuilder: (context, state) =>
                _slidePage(state, const OrdersPage()),
            routes: [
              GoRoute(
                path: 'booking',
                pageBuilder: (context, state) =>
                    _slidePage(state, const SelfGuidedBookingPage()),
                routes: [
                  GoRoute(
                    path: 'payment',
                    // Tanpa pesanan (mis. aplikasi dimuat ulang di halaman ini) -> kembali ke Pesanan.
                    redirect: (context, state) =>
                        state.extra is Order ? null : AppRoutes.orders,
                    pageBuilder: (context, state) => _slidePage(
                        state, PaymentPage(order: state.extra! as Order)),
                  ),
                ],
              ),
              GoRoute(
                path: 'booking-guide',
                pageBuilder: (context, state) =>
                    _slidePage(state, const SelfGuidedBookingPage(guide: true)),
                routes: [
                  GoRoute(
                    path: 'payment',
                    redirect: (context, state) =>
                        state.extra is Order ? null : AppRoutes.orders,
                    pageBuilder: (context, state) => _slidePage(
                        state, PaymentPage(order: state.extra! as Order)),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'history',
            pageBuilder: (context, state) =>
                _slidePage(state, const HistoryPage()),
            routes: [
              GoRoute(
                path: 'detail',
                redirect: (context, state) =>
                    state.extra is HistoryItem ? null : AppRoutes.history,
                pageBuilder: (context, state) => _detailPage(state,
                    HistoryDetailPage(item: state.extra! as HistoryItem)),
              ),
            ],
          ),
          GoRoute(
            path: 'collection',
            pageBuilder: (context, state) =>
                _instantPage(state, const CollectionPage()),
            routes: [
              GoRoute(
                path: 'detail',
                redirect: (context, state) =>
                    state.extra is HistoryItem ? null : AppRoutes.collection,
                pageBuilder: (context, state) => _detailPage(state,
                    HistoryDetailPage(item: state.extra! as HistoryItem)),
              ),
            ],
          ),
          GoRoute(
            path: 'ticket-history',
            pageBuilder: (context, state) =>
                _instantPage(state, const TicketHistoryPage()),
            routes: [
              GoRoute(
                path: 'detail',
                // Tanpa pesanan (mis. aplikasi dimuat ulang di halaman ini) -> kembali ke Riwayat Tiket.
                redirect: (context, state) =>
                    state.extra is Order ? null : AppRoutes.ticketHistory,
                pageBuilder: (context, state) => _slidePage(
                    state, TicketDetailsPage(order: state.extra! as Order)),
              ),
            ],
          ),
          GoRoute(
            path: 'reviews',
            pageBuilder: (context, state) =>
                _instantPage(state, const ReviewsPage()),
            routes: [
              GoRoute(
                path: 'detail',
                // Tanpa data ulasan (mis. aplikasi dimuat ulang di halaman ini) -> kembali ke daftar Ulasan.
                redirect: (context, state) =>
                    state.extra is FeedbackEntry ? null : AppRoutes.reviews,
                pageBuilder: (context, state) => _slidePage(state,
                    ReviewDetailPage(entry: state.extra! as FeedbackEntry)),
              ),
            ],
          ),
          GoRoute(
            path: 'feedback',
            pageBuilder: (context, state) =>
                _slidePage(state, const FeedbackPage()),
          ),
          GoRoute(
            path: 'account-detail',
            pageBuilder: (context, state) =>
                _slidePage(state, const AccountDetailPage()),
            routes: [
              GoRoute(
                path: 'change-old',
                pageBuilder: (context, state) => _slidePage(
                    state, const ChangeEmailCodePage(forNewEmail: false)),
                routes: [
                  GoRoute(
                    path: 'new',
                    pageBuilder: (context, state) =>
                        _slidePage(state, const ChangeEmailNewPage()),
                    routes: [
                      GoRoute(
                        path: 'verify',
                        pageBuilder: (context, state) => _slidePage(state,
                            const ChangeEmailCodePage(forNewEmail: true)),
                        routes: [
                          GoRoute(
                            path: 'confirm',
                            pageBuilder: (context, state) => _slidePage(
                                state, const ChangeEmailConfirmPage()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.comingSoon,
        pageBuilder: (context, state) => _slidePage(state, const NextPage()),
      ),
    ],
  );
});
