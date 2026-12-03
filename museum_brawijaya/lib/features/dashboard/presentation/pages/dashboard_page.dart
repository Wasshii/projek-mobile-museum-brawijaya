import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:museum_brawijaya/core/l10n/app_localizer.dart';
import 'package:museum_brawijaya/core/l10n/language_provider.dart';
import 'package:museum_brawijaya/core/router/app_router.dart';
import 'package:museum_brawijaya/core/theme/app_text_styles.dart';
import 'package:museum_brawijaya/core/widgets/app_bottom_nav.dart';
import 'package:museum_brawijaya/core/widgets/blur_notice.dart';
import 'package:museum_brawijaya/core/widgets/language_sheet.dart';
import 'package:museum_brawijaya/core/widgets/top_toast.dart';
import 'package:museum_brawijaya/features/access/presentation/controllers/access_view_model.dart';
import 'package:museum_brawijaya/features/access/presentation/widgets/access_gate_dialog.dart';
import 'package:museum_brawijaya/features/access/presentation/widgets/access_expired_dialog.dart';
import 'package:museum_brawijaya/features/auth/domain/entities/app_user.dart';
import 'package:museum_brawijaya/features/auth/presentation/controllers/auth_view_model.dart';
import 'package:museum_brawijaya/features/dashboard/presentation/widgets/delete_account_dialog.dart';
import 'package:museum_brawijaya/features/dashboard/presentation/widgets/exit_dialog.dart';
import 'package:museum_brawijaya/core/widgets/top_toast_overlay.dart';
import 'package:museum_brawijaya/features/profile/presentation/controllers/security_view_model.dart';
import 'package:museum_brawijaya/features/ticket/presentation/controllers/ticket_activity_view_model.dart';
import 'package:museum_brawijaya/features/profile/presentation/widgets/profile_view.dart';
import 'package:museum_brawijaya/features/push/presentation/controllers/pending_route.dart';
import 'package:museum_brawijaya/features/dashboard/presentation/widgets/info_dialog.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/pages/chatbot_page.dart';
import 'package:museum_brawijaya/features/chatbot/presentation/widgets/chatbot_background.dart';

const Color _dark = Color(0xFF222222);

class _Feature {
  const _Feature(this.titleKey, this.descKey, this.icon, this.bg, this.fg);
  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color bg;
  final Color fg;
}

// Urutan kartu: Orders -> View History -> Feedback -> Floor Plan
const List<_Feature> _features = [
  _Feature('feat_orders', 'feat_orders_desc', Icons.confirmation_number,
      Color(0xFFC80000), Colors.white),
  _Feature('feat_history', 'feat_history_desc', Icons.menu_book_outlined,
      Color(0xFFF4FF00), Colors.black),
  _Feature('feat_feedback', 'feat_feedback_desc',
      Icons.chat_bubble_outline_rounded, Colors.black, Colors.white),
  _Feature('feat_floor', 'feat_floor_desc', Icons.map_outlined,
      Color(0xFF2BB500), Colors.white),
];

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage(
      {super.key,
      this.showInfo = false,
      this.showPasswordNotice = false,
      this.initialTab = 0});
  final bool
      showInfo; // true = tampilkan pop up Informasi (setelah daftar akun)

  /// true = tampilkan pop up "Password Berhasil Di Rubah" (setelah lupa password).
  final bool showPasswordNotice;
  final int initialTab; // 0 = Home, 1 = Profil
  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<int> _index = ValueNotifier(0); // kartu yang sedang aktif
  PageController? _pc;
  double _fraction = 0;
  late int _tab = widget.initialTab; // 0 = Home, 1 = Profil, 2 = Chat AI

  // Warna ikon status bar: terang di tab Chat AI (latar hitam), gelap di tab lain (sama dengan main.dart).
  static const SystemUiOverlayStyle _lightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // Android
    statusBarBrightness: Brightness.dark, // iOS
  );
  static const SystemUiOverlayStyle _darkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Android
    statusBarBrightness: Brightness.light, // iOS
  );

  late final AnimationController _menu = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 280))
    ..addStatusListener((_) => setState(() {}));

  static double _cardSize(double w) => (w * 0.689).clamp(220.0, 340.0);

  bool _toastOn = false;
  bool _leaving =
      false; // true = pop up "Log Out" sedang berjalan (ketukan lain diabaikan)
  Timer? _toastTimer;

  String _name =
      ''; // nama akun aktif (tetap tampil saat Log Out; berubah saat ganti akun)
  AccessViewModel get _access =>
      ref.read(accessViewModelProvider.notifier); // status kode akses

  @override
  void initState() {
    super.initState();
    _name = ref.read(authViewModelProvider.notifier).userName;
    // Selaraskan status Verifikasi Dua Langkah dari server; dan (setelah lupa password) tampilkan pop up berhasil
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(securityViewModelProvider.notifier).sync());
      if (widget.showPasswordNotice) {
        unawaited(showBlurNotice(
            context, ref.read(languageProvider).t('pw_changed'),
            stay: const Duration(seconds: 2)));
      }
    });
    // Ada yang meminta pop up Kode Akses (mis. kembali dari Detail Tiket sebelum kode dipakai)
    ref.listenManual(accessViewModelProvider.select((s) => s.gateRequests),
        (previous, next) => _onGateRequest());
    // Kode akses habis saat aplikasi dipakai: pemantau sudah membawa pengguna ke sini, lalu pop up ini muncul
    ref.listenManual(accessViewModelProvider.select((s) => s.expiredNotices),
        (previous, next) {
      if (next > (previous ?? 0)) _onAccessExpired();
    });
    // Aplikasi dibuka lewat notifikasi (mis. balasan ulasan): buka halamannya begitu dashboard tampil
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = ref.read(pendingRouteProvider);
      if (target == null) return;
      ref.read(pendingRouteProvider.notifier).set(null);
      context.go(target);
    });
    if (widget.showInfo) {
      // Pop up Informasi setelah dashboard terbuka (setelah daftar akun)
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) showInfoDialog(context);
      });
    }
  }

  void _onAccessExpired() {
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) showAccessExpiredDialog(context);
    });
  }

  void _onGateRequest() {
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted && !_access.isUnlocked) _showGate();
    });
  }

  Future<void> _showGate() async {
    final ok = await showAccessGateDialog(context);
    if (ok == true && mounted) _flashToast();
  }

  /// Pop up dari atas "Kode akses telah digunakan" selama 3 detik
  void _flashToast() {
    _toastTimer?.cancel();
    setState(() => _toastOn = true);
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toastOn = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final w = MediaQuery.sizeOf(context).width;
    final f = (_cardSize(w) + w * 0.04) / w; // lebar kartu + jarak antar kartu
    if (_pc == null || (f - _fraction).abs() > 0.001) {
      _fraction = f;
      _pc = PageController(viewportFraction: f, initialPage: _index.value)
        ..addListener(_onScroll);
    }
  }

  void _onScroll() {
    final p = _pc!.page;
    if (p == null) return;
    final i = p.round().clamp(0, _features.length - 1);
    if (i != _index.value) _index.value = i;
  }

  void _go(int delta) {
    final n = (_index.value + delta).clamp(0, _features.length - 1);
    _pc!.animateToPage(n,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic);
  }

  void _openFeature(int i) {
    // Semua fitur selain "Beli Tiket" terkunci sampai kode akses yang valid dimasukkan
    if (i != 0 && !_access.isUnlocked) {
      _showGate();
      return;
    }
    // Pindah halaman lewat router (core/router/app_router.dart)
    switch (i) {
      case 0:
        context.go(AppRoutes.orders);
      case 1:
        context.go(AppRoutes.history); // Lihat Histori
      case 2:
        context.go(AppRoutes.feedback);
      default:
        context.push(AppRoutes.comingSoon); // TODO: Floor Plan
    }
  }

  /// Menu samping "Koleksi": daftar benda yang disimpan dari Lihat Histori (tetap butuh kode akses)
  void _openCollection() {
    _menu.value = 0; // tutup menu seketika (berpindah menu tanpa animasi)
    if (!_access.isUnlocked) {
      _showGate();
      return;
    }
    context.go(AppRoutes.collection);
  }

  /// Profil > "Ganti Bahasa": pop up pilihan bahasa yang SAMA dengan saat awal masuk aplikasi.
  /// Bahasa berganti setelah Konfirmasi (tombol memuat 3 detik), lalu pop up turun ke bawah.
  void _openLanguage() {
    showLanguageSheet(context, ref.read(languageProvider).lang);
  }

  /// Menu samping "Ticket History": tidak butuh kode akses (pengguna harus bisa melihat tiketnya).
  void _openTicketHistory() {
    _menu.value = 0; // tutup menu seketika (berpindah menu tanpa animasi)
    context.go(AppRoutes.ticketHistory);
  }

  /// Menu samping "Ulasan": tidak butuh kode akses (pengguna harus bisa membaca balasan admin).
  void _openReviews() {
    _menu.value = 0; // tutup menu seketika (berpindah menu tanpa animasi)
    context.go(AppRoutes.reviews);
  }

  /// "Hapus Akun" (menu samping Home ATAU tab Profil): sheet merah + tombol Hapus yang aktif setelah 5 detik.
  /// Setelah akun terhapus di server -> keluar, kembali ke pilihan Login / Sign Up, dan pop up
  /// "Akun Telah Dihapus" turun dari atas.
  Future<void> _deleteAccount() async {
    if (_leaving) return;
    if (_menu.status != AnimationStatus.dismissed) {
      _menu.reverse(); // tutup menu dulu (bila terbuka)
    } // tutup menu dulu (bila terbuka)
    final deleted = await showDeleteAccountDialog(context);
    if (!deleted || !mounted) return;
    final userId = ref.read(authViewModelProvider.notifier).userId;
    unawaited(_access
        .forget(userId)); // catatan kode akses akun yang dihapus ikut dibuang
    ref
        .read(authViewModelProvider.notifier)
        .logout(); // hanya akun ini yang dibuang dari HP
    context.go(AppRoutes.onboardingChooser,
        extra: AppRoutes.accountDeletedNotice);
  }

  /// Log Out: pop up "Log Out" turun dari atas, jeda 5 detik, naik lagi, lalu keluar dan
  /// kembali ke halaman pilihan Login / Sign Up.
  Future<void> _logout() async {
    if (_leaving) return;
    _leaving = true;
    if (_menu.status != AnimationStatus.dismissed) _menu.reverse();
    await showTopToast(context, ref.read(languageProvider).t('toast_logout'));
    if (!mounted) return;
    ref
        .read(authViewModelProvider.notifier)
        .logout(); // akun aktif dibuang (kode akses ikut tidak berlaku)
    context.go(AppRoutes.onboardingChooser);
  }

  /// Menu samping "Keluar": pop up konfirmasi. "Tidak" = pop up ditutup dan pengguna kembali ke menu seperti sebelumnya.
  /// "Keluar" = aplikasi ditutup; sesi login TETAP tersimpan (bukan Log Out), jadi saat dibuka lagi pengguna masih
  /// masuk. Status online/offline diurus PresenceTracker. Menutup aplikasi lewat kode hanya didukung Android.
  Future<void> _confirmExit() async {
    final exit = await showExitDialog(context);
    if (!exit || !mounted) return;
    await SystemNavigator.pop();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _pc?.dispose();
    _menu.dispose();
    _index.dispose();
    super.dispose();
  }

  /// Saklar Verifikasi Dua Langkah: hidup / mati, lalu pop up gelap berisi centang selama 2 detik (ketuk = lewati).
  Future<void> _toggleTwoStep(bool enable) async {
    final err =
        await ref.read(securityViewModelProvider.notifier).setTwoStep(enable);
    if (!mounted) return;
    final lc = ref.read(languageProvider);
    if (err != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(lc.t(err))));
      return;
    }
    unawaited(showBlurNotice(
        context, lc.t(enable ? 'twostep_on' : 'twostep_off'),
        stay: const Duration(seconds: 2)));
  }

  /// Pindah tab (Home / Profil / Chat AI). Keyboard ditutup dulu supaya tidak tertinggal di tab lain.
  void _selectTab(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (i == _tab) return;
    setState(() => _tab = i);
  }

  /// Buka menu samping (satu menu yang sama untuk Home dan Chat AI).
  void _openMenu() {
    FocusManager.instance.primaryFocus?.unfocus();
    _menu.forward();
  }

  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);
    final menuOpen = _menu.status != AnimationStatus.dismissed;

    // Ganti akun (atau akun lain baru masuk): kembali ke Home dengan nama akun yang baru.
    ref.listen<AppUser?>(authViewModelProvider, (previous, next) {
      if (next == null) return;
      if (previous == null || previous.id != next.id) {
        setState(() {
          _name = next.name;
          _tab = 0;
        });
        unawaited(ref.read(securityViewModelProvider.notifier).sync());
      }
    });

    return PopScope(
      canPop: !menuOpen && _tab != 2,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (menuOpen) {
          _menu.reverse(); // tombol back sistem menutup menu
        } else if (_tab == 2) {
          setState(() => _tab = 0); // dari Chat AI kembali ke Home
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        // Ukuran body tetap saat keyboard muncul: hanya tab Chat AI yang punya kolom input, dan ia mengatur
        // jarak keyboard sendiri (sapaan tidak bergeser, latar tidak digambar ulang).
        resizeToAvoidBottomInset: false,
        // Latar Profil abu-abu (#EEEEEE), Home putih; berganti halus mengikuti tab.
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _tab == 2 ? _lightIcons : _darkIcons,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            // Home putih, Profil abu-abu (#EEEEEE), Chat AI hitam; berganti halus mengikuti tab.
            color: _tab == 1
                ? const Color(0xFFEEEEEE)
                : (_tab == 2 ? Colors.black : Colors.white),
            child: Stack(
              children: [
                // ---- Chat AI: latar gradien (satu layar penuh, di balik status bar & bar bawah) ----
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _tab == 2 ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const RepaintBoundary(child: ChatbotBackground()),
                    ),
                  ),
                ),
                // ---- Chat AI: sapaan + form input (memudar masuk / keluar seperti tab lain) ----
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: _tab != 2,
                    child: AnimatedOpacity(
                      opacity: _tab == 2 ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: ChatbotPage(active: _tab == 2),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        // Dua tab ditumpuk agar posisi kartu tetap tersimpan saat pindah tab
                        child: Stack(
                          children: [
                            _fade(_tab == 0, _homeBody(lc)),
                            _fade(
                              _tab == 1,
                              ProfileView(
                                onSecurity: () => context.go(AppRoutes
                                    .accountDetail), // Detail Data Akun: halaman baru
                                onLanguage: _openLanguage,
                                onTwoStep: _toggleTwoStep,
                                onLogout: _logout,
                                onDelete: _deleteAccount,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Bar bawah SATU untuk semua tab: tidak ikut berpindah, hanya garis penanda yang bergeser.
                      AppBottomNavSlot(
                          current: _tab,
                          hideWhenKeyboard: _tab == 2,
                          onTap: _selectTab),
                    ],
                  ),
                ),
                // Tombol menu (side bar): SATU tombol untuk Home dan Chat AI, tidak ikut berpindah halaman.
                // Di tab Profil memudar (sama seperti sebelumnya, Profil memang tanpa tombol menu).
                Positioned.fill(
                  child: SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 28, 28, 0),
                        child: IgnorePointer(
                          ignoring: _tab == 1,
                          child: AnimatedOpacity(
                            opacity: _tab == 1 ? 0 : 1,
                            duration: const Duration(milliseconds: 250),
                            child: _MenuButton(
                                onTap: _openMenu,
                                showDot:
                                    ref.watch(ticketActivityProvider).showDot),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (menuOpen) Positioned.fill(child: _menuOverlay(lc)),
                TopToast(visible: _toastOn, message: lc.t('gate_used')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fade(bool visible, Widget child) => Positioned.fill(
        child: IgnorePointer(
          ignoring: !visible,
          child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: child),
        ),
      );

  // ------------------------- HOME -------------------------
  Widget _homeBody(AppLocalizer lc) {
    final w = MediaQuery.sizeOf(context).width;
    final card = _cardSize(w);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 28, 28, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('${lc.t('dash_welcome')}\n$_name',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.dash(
                        size: 30, weight: FontWeight.w800, height: 1.2)),
              ),
              const SizedBox(width: 12),
              const SizedBox(
                  width: 38,
                  height:
                      38), // ruang tombol menu (tombolnya digambar di lapisan bersama)
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: const Alignment(0, -0.3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: card,
                  child: PageView.builder(
                    key: ValueKey(_fraction),
                    controller: _pc,
                    itemCount: _features.length,
                    itemBuilder: (_, i) => AnimatedBuilder(
                      animation: _pc!,
                      builder: (_, __) {
                        var page = _index.value.toDouble();
                        if (_pc!.hasClients && _pc!.position.haveDimensions) {
                          page = _pc!.page ?? page;
                        }
                        final d = (page - i).abs().clamp(0.0, 1.0);
                        return Center(
                          child: Transform.scale(
                            scale: 1 -
                                0.1 * d, // kartu di samping sedikit lebih kecil
                            child: _FeatureCard(
                                feature: _features[i],
                                size: card,
                                lc: lc), // kartu hanya tampilan, aksi ada di tombol
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _controls(lc),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _controls(AppLocalizer lc) {
    return ValueListenableBuilder<int>(
      valueListenable: _index,
      builder: (_, i, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Arrow(
                icon: Icons.chevron_left_rounded,
                enabled: i > 0,
                onTap: () => _go(-1)),
            GestureDetector(
              onTap: () => _openFeature(i),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                  decoration: BoxDecoration(
                      color: _dark, borderRadius: BorderRadius.circular(16)),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(lc.t(_features[i].titleKey),
                        key: ValueKey(_features[i].titleKey),
                        textAlign: TextAlign.center,
                        style:
                            AppTextStyles.dash(size: 20, color: Colors.white)),
                  ),
                ),
              ),
            ),
            _Arrow(
                icon: Icons.chevron_right_rounded,
                enabled: i < _features.length - 1,
                onTap: () => _go(1)),
          ],
        ),
      ),
    );
  }

  // ------------------------- MENU SAMPING -------------------------
  Widget _menuOverlay(AppLocalizer lc) {
    // Menu samping hanya berisi fitur yang alurnya sudah selesai; Bahasa, Log Out, dan Hapus Akun
    // sudah pindah ke tab Profil.
    const items = [
      ('menu_tickets', false),
      ('menu_collection', false),
      ('menu_reviews', false),
      ('menu_exit', false),
    ];
    final showDot = ref
        .watch(ticketActivityProvider)
        .showDot; // ada aktivitas tiket (beli / batal / belum dibayar)
    return AnimatedBuilder(
      animation: _menu,
      builder: (_, __) {
        final t = Curves.easeOut.transform(_menu.value);
        return Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14 * t, sigmaY: 14 * t),
                child: Container(color: Color.fromRGBO(0, 0, 0, 0.5 * t)),
              ),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    right: 26,
                    top: 24,
                    child: Opacity(
                      opacity: t,
                      child: IconButton(
                        onPressed: _menu.reverse,
                        icon: const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 32),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, -0.2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < items.length; i++)
                          Builder(builder: (_) {
                            final v = Curves.easeOut.transform(
                                ((_menu.value - 0.15 - i * 0.08) / 0.5)
                                    .clamp(0.0, 1.0));
                            return Opacity(
                              opacity: v,
                              child: Transform.translate(
                                offset: Offset(0, 16 * (1 - v)),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    if (items[i].$1 == 'menu_tickets') {
                                      _openTicketHistory();
                                    }
                                    if (items[i].$1 == 'menu_collection') {
                                      _openCollection();
                                    }
                                    if (items[i].$1 == 'menu_reviews') {
                                      _openReviews();
                                    }
                                    if (items[i].$1 == 'menu_exit') {
                                      _confirmExit();
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 40, vertical: 17),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        items[i].$1 == 'menu_exit'
                                            // "Keluar": teks merah di atas pil gelap
                                            ? Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 50,
                                                        vertical: 14),
                                                decoration: BoxDecoration(
                                                    color:
                                                        const Color(0x66000000),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            26)),
                                                child: Text(lc.t('menu_exit'),
                                                    style: AppTextStyles.dash(
                                                        size: 20,
                                                        color: const Color(
                                                            0xFFFF0000))),
                                              )
                                            : Text(lc.t(items[i].$1),
                                                style: AppTextStyles.dash(
                                                    size: 20,
                                                    color: Colors.white)),
                                        // Titik merah di kanan "Ticket History" (teks tetap di tengah)
                                        if (items[i].$1 == 'menu_tickets' &&
                                            showDot)
                                          const Positioned(
                                              right: -16,
                                              top: 0,
                                              child: _RedDot()),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ============================ Widget kecil ============================

/// Titik merah penanda aktivitas tiket.
class _RedDot extends StatelessWidget {
  const _RedDot({this.size = 10});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
          color: Color(0xFFFF0000), shape: BoxShape.circle));
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onTap, this.showDot = false});
  final VoidCallback onTap;

  /// true = titik merah di pojok kanan atas ikon (ada aktivitas tiket).
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w) => Container(
        width: w,
        height: 2.5,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(2)));
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.only(right: 9),
            decoration: BoxDecoration(
                color: _dark, borderRadius: BorderRadius.circular(11)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [bar(19), const SizedBox(height: 5), bar(10)],
            ),
          ),
          if (showDot)
            const Positioned(right: -4, top: -4, child: _RedDot(size: 12)),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(
      {required this.icon, required this.enabled, required this.onTap});
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.25, // redup di kartu pertama / terakhir
        duration: const Duration(milliseconds: 200),
        child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 44, color: Colors.black)),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard(
      {required this.feature, required this.size, required this.lc});
  final _Feature feature;
  final double size;
  final AppLocalizer lc;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding:
          EdgeInsets.fromLTRB(size * 0.15, size * 0.13, size * 0.1, size * 0.2),
      decoration: BoxDecoration(
          color: feature.bg, borderRadius: BorderRadius.circular(size * 0.25)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(feature.icon, size: 46, color: feature.fg),
          SizedBox(
            width: size * 0.62,
            child: Text(lc.t(feature.descKey),
                style: AppTextStyles.dash(
                    size: 19, color: feature.fg, height: 1.25)),
          ),
        ],
      ),
    );
  }
}
