# Arsitektur Aplikasi Museum Brawijaya

**Pola: Feature-first + MVVM + Repository (Clean Architecture ringan), dengan Riverpod 3 + go_router,
disusun mengikuti panduan perkuliahan "App Architecture & Design Patterns" (Pemrograman Mobile).**

Dokumen ini menjelaskan *apa* arsitekturnya, *di mana* setiap kode berada, *bagaimana* ia memenuhi panduan,
dan *bagaimana* menghubungkannya ke web / database nanti. Tampilan dan perilaku aplikasi tidak diubah;
yang berubah hanya letak dan pembagian tanggung jawab kode.

---

## 1. Gambaran besar

Mengikuti slide 7 (lapisan menurut panduan arsitektur Flutter) dan slide 16 (aturan dependensi):

```
┌──────────────────────────── PRESENTATION  (UI layer) ────────────────────────────┐
│  Page / Widget (View)  ──ref.watch──►  Controller (ViewModel = Riverpod Notifier)│
│  hanya tampilan         ◄──ref.read──  state (immutable) + aksi UI, tanpa context │
└───────────────────────────────────────┬──────────────────────────────────────────┘
                                        │ hanya berbicara ke DOMAIN
┌───────────────────────────────────────▼──────────────────────────────────────────┐
│  DOMAIN   (Dart murni, tanpa import Flutter)                                     │
│  entities/  ·  repositories/ (interface)  ·  usecases/ (aturan bisnis)           │
└───────────────────────────────────────▲──────────────────────────────────────────┘
                                        │ data MENGIMPLEMENTASIKAN interface domain
┌───────────────────────────────────────┴──────────────────────────────────────────┐
│  DATA                                                                            │
│  repositories/ (XRepositoryImpl)  ──►  datasources/ (Dummy sekarang, Remote nanti)│
│  models/ (DTO: JSON ⇄ objek ⇄ entity)                                            │
└──────────────────────────────────────────────────────────────────────────────────┘

  core/di/app_providers.dart  merakit semua lapisan di atas dengan Provider Riverpod
  core/router/app_router.dart mengatur perpindahan halaman dengan go_router
```

| Lapisan | Tugas | Boleh mengimpor |
|---|---|---|
| **presentation** | Menampilkan data, menangkap aksi pengguna, memegang state layar | domain |
| **domain** | Entity, kontrak repository, aturan bisnis (use case) | tidak ada (Dart murni) |
| **data** | Repository impl, data source (API / database / dummy), DTO | domain |

**Aturan dependensi sudah diperiksa pada kode ini** (hasilnya bersih): domain tidak mengimpor Flutter / data /
presentation / `core`; presentation tidak mengimpor data; data tidak mengimpor Flutter maupun presentation;
ViewModel tidak memakai `BuildContext`. Satu-satunya tempat yang menyebut class `Dummy...` dan `...Impl`
adalah `core/di/app_providers.dart`. ViewModel mengambil repository / use case lewat provider di `core/di`
(akar perakitan), bukan dengan mengimpor class dari folder `data`.

---

## 2. Kesesuaian dengan panduan (per slide)

| Panduan | Penerapan di proyek | Lokasi |
|---|---|---|
| **Slide 5**: pisahkan tanggung jawab (jangan semua di satu widget) | Logika dulu di `State` + `build()`; kini dipecah View / ViewModel / Repository | `features/*/presentation` |
| **Slide 6** Separation of Concerns | Tiap lapisan satu tugas (tabel di atas) | semua fitur |
| **Slide 6** Single Source of Truth | Data dimiliki repository; status bookmark hanya ada di `savedItemsViewModelProvider` (dipakai daftar, Koleksi, dan detail) | `saved_items_view_model.dart` |
| **Slide 6** Unidirectional Data Flow | State mengalir ke bawah (`ref.watch`), event ke atas (`ref.read(...notifier).aksi()`) | semua halaman |
| **Slide 6** Dependency Inversion | Interface repository dimiliki domain; data mengimplementasikannya; dependensi dikirim lewat Provider | `domain/repositories`, `core/di` |
| **Slide 7** UI layer: Views + ViewModels | Pages/Widgets + Controllers | `presentation/pages`, `presentation/controllers` |
| **Slide 7** Domain layer (opsional): Use cases | Dipakai di 7 aturan bisnis yang nyata (lihat 4.3); aksi tanpa aturan langsung ke repository | `domain/usecases` |
| **Slide 7** Data layer: Repositories + Services | Repository impl + data source (peran "service") | `data/repositories`, `data/datasources` |
| **Slide 8** Repository pattern | Interface → implementasi memakai data source → mudah di-mock (`overrideWithValue` di tes) | `domain/repositories`, `data/repositories` |
| **Slide 8** kekurangan: perlu memetakan model data ke model domain | Dikerjakan lewat DTO (`toEntity`, `fromEntity`, `fromJson`, `toJson`) | `data/models` |
| **Slide 9** MVVM | View tipis; ViewModel memegang state & memanggil repository / use case; View rebuild otomatis | `presentation` |
| **Slide 12 & 15** Clean + feature-first | Satu folder per fitur dengan `domain/ data/ presentation/` (struktur di bagian 3) | `features/` |
| **Slide 15** `core/ // router, DI, utilitas` | `core/router`, `core/di`, `core/utils` (+ `l10n`, `theme`, `widgets`) | `core/` |
| **Slide 16** dependency rule | Diperiksa otomatis (lihat bagian 1) | seluruh `lib/` |
| **Slide 17** ephemeral vs app state | Tabel di bagian 5 | pages vs controllers |
| **Slide 18** peta tool: `flutter_riverpod 3.x`, `go_router`, DI | Riverpod 3 untuk state & DI, go_router untuk routing; `get_it` tidak dipakai (Provider Riverpod sudah menjadi DI) | `pubspec.yaml`, bagian 6 |
| **Lab**: feature-first + Riverpod + go_router + repository yang bisa di-mock | Semuanya diterapkan; tes memakai `ProviderContainer(overrides: ...)` | `test/` |

---

## 3. Struktur folder

```
lib/
├── core/
│   ├── di/
│   │   └── app_providers.dart
│   ├── l10n/
│   │   ├── app_lang.dart
│   │   ├── app_localizer.dart
│   │   ├── app_strings.dart
│   │   └── language_provider.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   └── app_text_styles.dart
│   ├── utils/
│   │   ├── date_utils.dart
│   │   ├── formatters.dart
│   │   └── input_formatters.dart
│   ├── widgets/
│   │   ├── black_button.dart
│   │   ├── blur_dialog.dart
│   │   ├── input_box.dart
│   │   ├── next_page.dart
│   │   ├── step_header.dart
│   │   └── top_toast.dart
│   └── app.dart
├── features/
│   ├── access/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── access_data_source.dart
│   │   │   │   └── dummy_access_data_source.dart
│   │   │   └── repositories/
│   │   │       └── access_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── repositories/
│   │   │   │   └── access_repository.dart
│   │   │   └── usecases/
│   │   │       └── verify_access_code.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── access_view_model.dart
│   │       └── widgets/
│   │           └── access_gate_dialog.dart
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_data_source.dart
│   │   │   │   └── dummy_auth_data_source.dart
│   │   │   ├── models/
│   │   │   │   ├── app_user_dto.dart
│   │   │   │   └── registration_request_dto.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── app_user.dart
│   │   │   │   ├── country.dart
│   │   │   │   └── registration_request.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   ├── usecases/
│   │   │   │   ├── register_user.dart
│   │   │   │   ├── submit_contact.dart
│   │   │   │   └── verify_code.dart
│   │   │   └── validators/
│   │   │       └── auth_validators.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   ├── auth_view_model.dart
│   │       │   └── sign_up_view_model.dart
│   │       ├── pages/
│   │       │   ├── password_page.dart
│   │       │   ├── register_page.dart
│   │       │   ├── signup_name_page.dart
│   │       │   └── verify_page.dart
│   │       └── widgets/
│   │           ├── auth_scaffold.dart
│   │           ├── auth_toggle.dart
│   │           └── country_sheet.dart
│   ├── dashboard/
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── dashboard_page.dart
│   │       └── widgets/
│   │           └── info_dialog.dart
│   ├── feedback/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── dummy_feedback_data_source.dart
│   │   │   │   └── feedback_data_source.dart
│   │   │   └── repositories/
│   │   │       └── feedback_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── repositories/
│   │   │   │   └── feedback_repository.dart
│   │   │   └── usecases/
│   │   │       └── validate_feedback.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── feedback_view_model.dart
│   │       ├── pages/
│   │       │   └── feedback_page.dart
│   │       └── widgets/
│   │           └── thank_you_dialog.dart
│   ├── history/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── dummy_history_data_source.dart
│   │   │   │   ├── history_data_source.dart
│   │   │   │   └── history_dummy_data.dart
│   │   │   ├── models/
│   │   │   │   └── history_item_dto.dart
│   │   │   └── repositories/
│   │   │       └── history_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── history_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── history_repository.dart
│   │   │   └── usecases/
│   │   │       └── filter_history_items.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   ├── browse_state.dart
│   │       │   ├── collection_view_model.dart
│   │       │   ├── history_list_view_model.dart
│   │       │   └── saved_items_view_model.dart
│   │       ├── pages/
│   │       │   ├── collection_page.dart
│   │       │   ├── history_detail_page.dart
│   │       │   └── history_page.dart
│   │       └── widgets/
│   │           ├── history_widgets.dart
│   │           └── save_toast_mixin.dart
│   ├── onboarding/
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── language_sheet.dart
│   │       │   ├── onboarding_page.dart
│   │       │   └── splash_page.dart
│   │       └── widgets/
│   │           └── collage_header.dart
│   └── ticket/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── dummy_ticket_data_source.dart
│       │   │   └── ticket_data_source.dart
│       │   ├── models/
│       │   │   └── order_dto.dart
│       │   └── repositories/
│       │       └── ticket_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   └── order.dart
│       │   ├── repositories/
│       │   │   └── ticket_repository.dart
│       │   ├── usecases/
│       │   │   └── create_order.dart
│       │   └── ticket_pricing.dart
│       └── presentation/
│           ├── controllers/
│           │   ├── booking_view_model.dart
│           │   └── payment_view_model.dart
│           ├── pages/
│           │   ├── booking_page.dart
│           │   ├── orders_page.dart
│           │   ├── payment_page.dart
│           │   └── ticket_details_page.dart
│           └── widgets/
│               ├── access_code_dialog.dart
│               └── booking_confirm_sheet.dart
└── main.dart
```

Cocok dengan struktur di slide 15, dengan padanan nama berikut:

| Slide 15 | Proyek ini |
|---|---|
| `domain/entities/` | sama |
| `domain/repositories/` (interface) | sama |
| `domain/usecases/` | sama |
| `data/models/` (DTO) | sama |
| `data/datasources/` (Drift / API) | sama: `...DataSource` (abstrak) + `Dummy...DataSource` |
| `data/repositories/` (`...RepositoryImpl`) | sama |
| `presentation/pages/` | sama (`*_page.dart`, class `*Page`) |
| `presentation/controllers/` (Riverpod / Bloc) | sama: berisi **ViewModel** (`Notifier` Riverpod), karena MVVM memakai istilah ViewModel |
| `presentation/widgets/` | sama |

Tidak semua fitur punya semua lapisan: `onboarding` dan `dashboard` hanya presentation
(tidak punya data sendiri), sehingga tidak dipaksakan memiliki `domain/` atau `data/`.

---

## 4. Peran tiap bagian dengan contoh dari kode ini

### 4.1 Entity (domain)

Data murni tanpa UI, mis. `Order`, `HistoryItem`, `AppUser`, `Country`. Entity tidak tahu bagaimana ia disimpan atau dikirim.

### 4.2 Repository (domain = kontrak, data = isi)

```dart
// domain/repositories/history_repository.dart  (kontrak)
abstract class HistoryRepository {
  Future<List<HistoryItem>> getItems();
  Future<Set<String>> getSavedIds(String userId);
  Future<bool> toggleSaved({required String userId, required String itemId});
}

// data/repositories/history_repository_impl.dart  (isi)
class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._dataSource);
  final HistoryDataSource _dataSource;          // dummy sekarang, web nanti
  @override
  Future<List<HistoryItem>> getItems() async =>
      (await _dataSource.fetchItems()).map((d) => d.toEntity()).toList();
  ...
}
```

Repository: `AuthRepository`, `TicketRepository`, `AccessRepository`, `HistoryRepository`, `FeedbackRepository`.

### 4.3 Use case (domain, opsional menurut slide 7)

Dibuat **hanya untuk aturan bisnis yang nyata** (menghindari boilerplate, lihat catatan slide 12):

| Use case | Aturan |
|---|---|
| `SubmitContact` | format email/telepon benar → belum terdaftar (cegah duplikat) → kirim kode |
| `VerifyCode` | kode tidak kosong dan benar |
| `RegisterUser` | password kuat → akun dibuat |
| `VerifyAccessCode` | kode tidak kosong → diperiksa repository |
| `CreateOrder` | jumlah minimal 1, cara bayar wajib dipilih |
| `FilterHistoryItems` | pencarian keyword + jenis digabung (AND) |
| `ValidateFeedback` | ulasan tidak kosong, bintang minimal 1 |

Aksi tanpa aturan (mis. simpan bookmark, kirim ulang kode) langsung dari ViewModel ke repository.

### 4.4 Data: DTO, data source, repository impl

* **DTO** (`data/models`): bentuk data seperti di web (JSON): `fromJson`, `toJson`, `toEntity`.
* **Data source** (`data/datasources`): *satu-satunya* yang tahu dari mana data berasal.
  `HistoryDataSource` abstrak → `DummyHistoryDataSource` (sekarang) → `RemoteHistoryDataSource` (nanti).
* **Repository impl**: memanggil data source, memetakan DTO → entity.

### 4.5 ViewModel = Riverpod `Notifier` (presentation/controllers)

Tiap ViewModel adalah `Notifier<State>`: **state tidak berubah (immutable)**, diganti utuh lewat `state = state.copyWith(...)`.
Tanpa `BuildContext`, tanpa import `material.dart`. Dibaca halaman lewat provider-nya.

| ViewModel (provider) | Jenis provider | State | Tugas |
|---|---|---|---|
| `AuthViewModel` (`authViewModelProvider`) | global | `AppUser?` | Akun yang sedang masuk |
| `SignUpViewModel` | global | `SignUpState` | Alur daftar 4 langkah (memakai 3 use case) |
| `AccessViewModel` | global | `AccessState` | Status fitur terbuka + permintaan pop up kode |
| `SavedItemsViewModel` | global | `SavedItemsState` | Sumber tunggal bookmark (muat ulang saat akun berganti) |
| `BookingViewModel` | `autoDispose` | `BookingState` | Jumlah, cara bayar, total, buat pesanan (`CreateOrder`) |
| `PaymentViewModel` | `autoDispose.family(Order)` | `PaymentState` | Timer pembayaran, hitung mundur QR, pencatatan lunas |
| `FeedbackViewModel` | `autoDispose` | `FeedbackState` | Bintang, tahap loading/form/selesai |
| `HistoryListViewModel` | `autoDispose` | `BrowseState` | Daftar benda, pencarian, filter jenis, halaman |
| `CollectionViewModel` | `autoDispose` | `BrowseState` | Daftar benda tersimpan (salinan saat dibuka) |

`autoDispose` = dibuang otomatis saat halaman ditutup (timer di `PaymentViewModel` ikut berhenti lewat `ref.onDispose`).
`family` = satu ViewModel per argumen (satu per pesanan).

### 4.6 Page / Widget (presentation)

Hanya menggambar dan meneruskan sentuhan. Halaman adalah `ConsumerWidget` / `ConsumerStatefulWidget`:

```dart
class HistoryPage extends ConsumerStatefulWidget { ... }

class _HistoryPageState extends ConsumerState<HistoryPage> {
  @override
  Widget build(BuildContext context) {
    final lc = ref.watch(languageProvider);                 // teks sesuai bahasa
    final vm = ref.watch(historyListViewModelProvider);     // BrowseState -> rebuild otomatis
    final saved = ref.watch(savedItemsViewModelProvider).ids;
    ...
  }
  void _setCategory(HistoryCategory? c) =>
      ref.read(historyListViewModelProvider.notifier).setCategory(c);   // aksi (event ke atas)
}
```

Aturan: `ref.watch` hanya di `build`; di event handler / `initState` pakai `ref.read` / `ref.listenManual`.

### 4.7 DI = Provider Riverpod (`core/di/app_providers.dart`)

```dart
final historyDataSourceProvider = Provider<HistoryDataSource>((ref) => DummyHistoryDataSource());
final historyRepositoryProvider = Provider<HistoryRepository>(
    (ref) => HistoryRepositoryImpl(ref.watch(historyDataSourceProvider)));
```

Urutan perakitan: **DataSource → Repository (Impl) → UseCase → ViewModel**. Setiap objek menerima dependensinya
lewat `ref.watch(...)`, tidak membuatnya sendiri (slide 3 & 6: Dependency Injection / Dependency Inversion).

### 4.8 Routing = go_router (`core/router/app_router.dart`)

Semua alamat ada di satu tempat (`AppRoutes`) dan ditulis **bersarang** supaya tumpukan halaman terbentuk otomatis:

```
/                                    Splash
/onboarding                          Onboarding
  /onboarding/signup                 Daftar: nama
    .../contact                      Daftar: email / telepon
      .../verify                     Daftar: kode
        .../password                 Daftar: password
/dashboard                           Dashboard
  /dashboard/orders                  Pilih jenis tiket
    /dashboard/orders/booking        Form pemesanan
      /dashboard/orders/booking/payment   Pembayaran   (extra: Order)
  /dashboard/history                 Lihat Histori
    /dashboard/history/detail        Detail benda      (extra: HistoryItem)
  /dashboard/collection              Koleksi
    /dashboard/collection/detail     Detail benda      (extra: HistoryItem)
  /dashboard/feedback                Feedback
/coming-soon                         Placeholder (Login, Tiket Pemandu, Floor Plan)
```

| Kebutuhan | Cara |
|---|---|
| Buka halaman anak | `context.go(AppRoutes.orders)` (tumpukan: Dashboard → Orders) |
| Kembali satu halaman | `context.pop()` |
| "Kembali ke Pesanan" (Cancel pembayaran) | `context.go(AppRoutes.orders)` |
| "Kembali ke Dashboard" | `context.go(AppRoutes.dashboard)` |
| Setelah daftar berhasil / Log Out | `context.go(AppRoutes.dashboard, extra: true)` / `context.go(AppRoutes.onboardingChooser)` |
| Halaman yang tidak punya induk (placeholder) | `context.push(AppRoutes.comingSoon)` |

Dialog dan bottom sheet tetap memakai `Navigator.of(context).pop()` (bukan halaman).
Rute `payment` dan `detail` punya `redirect`: jika data `extra` hilang (mis. aplikasi dimuat ulang di halaman itu),
pengguna dikembalikan ke halaman induknya.

---

## 5. Dua jenis state (slide 17)

| Jenis | Contoh di proyek | Disimpan di |
|---|---|---|
| **Ephemeral** (hanya satu widget) | isi `TextField` (controller), tab terpilih di detail, animasi layar hijau, getar (*shake*), pesan error yang sedang tampil, ikon "tersalin" | `State` widget (`setState`) |
| **App state** (dibagi / perlu diuji) | akun masuk, status kode akses, data pendaftaran, daftar histori + bookmark, jumlah & total booking, timer pembayaran | ViewModel (Riverpod `Notifier`) |

Aturan praktis dari panduan: satu widget saja yang butuh → `setState`; dibagi antar halaman atau perlu diuji → ViewModel.

---

## 6. State management, routing, dan DI (slide 18)

| Peta panduan | Dipakai? | Catatan |
|---|---|---|
| `flutter_riverpod 3.x` (default baru) | **Ya** | `Notifier` + state immutable; DI lewat `Provider` |
| `go_router` (standar router) | **Ya** | rute bersarang, `CustomTransitionPage` untuk animasi geser + fade |
| `get_it + injectable` | Tidak | Provider Riverpod sudah berfungsi sebagai DI |
| `provider 6.x` (legacy) | Tidak lagi | dihapus dari `pubspec.yaml` |
| `flutter_bloc` | Tidak | tidak diperlukan untuk skala proyek ini |

Catatan penting Riverpod 3:

* **Notifier dibuat ulang saat provider dibangun ulang** (mis. `SavedItemsViewModel` memuat ulang saat akun berganti).
  Jadi jangan menyimpan referensi notifier lama di variabel yang hidup lama; ambil lagi lewat `ref.read(provider.notifier)`.
* `autoDispose`: tanpa pendengar, state dibuang. Di tes, pasang pendengar (`container.listen`) agar state bertahan.
* Pekerjaan `async` di ViewModel mengecek penanda `disposed` (lewat `ref.onDispose`) sebelum mengubah state.

---

## 7. Klasifikasi komponen proyek (seperti latihan di slide 20–43)

| Aktivitas di proyek | MVVM + Repository | Clean | File |
|---|---|---|---|
| Mendefinisikan `Order` (jumlah, total, kode akses) | **Model** | **Domain** (entity) | `ticket/domain/entities/order.dart` |
| Menampilkan `TextField` jumlah tiket dan tombol Next | **View** | **Presentation** | `ticket/presentation/pages/booking_page.dart` |
| Menerima aksi Next, menghitung total, memanggil pembuatan pesanan | **ViewModel** | **Presentation** | `ticket/presentation/controllers/booking_view_model.dart` |
| Jumlah minimal 1 dan cara bayar wajib dipilih | (aturan bisnis) | **Domain** (use case) | `ticket/domain/usecases/create_order.dart` |
| Mencegah email/telepon duplikat saat daftar (setara "NIM duplikat") | (aturan bisnis) | **Domain** (use case) | `auth/domain/usecases/submit_contact.dart` |
| Mendeklarasikan `HistoryRepository` (interface) | **Repository** (kontrak) | **Domain** | `history/domain/repositories/history_repository.dart` |
| Mengambil daftar benda dari REST API (nanti) | **Repository** | **Data** | `history/data/repositories/history_repository_impl.dart` |
| Membaca respons JSON dan mengubahnya menjadi objek | (mapper) | **Data** (DTO) | `history/data/models/history_item_dto.dart` |
| Menyimpan bookmark ke sumber data | **Repository** | **Data** | `HistoryRepositoryImpl.toggleSaved` |
| Menampilkan `ListView` daftar benda, loading, pesan error | **View** | **Presentation** | `history/presentation/pages/history_page.dart` |
| Mengelola state pencarian, filter, halaman | **ViewModel** | **Presentation** | `history/presentation/controllers/history_list_view_model.dart` |
| Timer 10 detik pembayaran dan hitung mundur QR | **ViewModel** | **Presentation** | `ticket/presentation/controllers/payment_view_model.dart` |
| Mengatur alamat halaman dan transisi | (navigasi) | **Core** (router) | `core/router/app_router.dart` |
| Merakit data source → repository → use case | (DI) | **Core** (DI) | `core/di/app_providers.dart` |

---

## 8. Alur contoh: menyimpan benda di "Lihat Histori"

```
Sentuh ikon bookmark (HistoryRow)
  └► _HistoryPageState._toggleSaved(item)                          [View]
       └► ref.read(savedItemsViewModelProvider.notifier).toggle(id)  [ViewModel]
            └► historyRepositoryProvider → HistoryRepository.toggleSaved(...)   [kontrak, domain]
                 └► HistoryRepositoryImpl                           [data]
                      └► HistoryDataSource.toggleSaved(...)         [Dummy sekarang / Remote nanti]
            ◄─ true / false  →  state = SavedItemsState(ids: ...)
  ◄─ semua halaman yang ref.watch(savedItemsViewModelProvider) rebuild otomatis
     (daftar, Koleksi, detail); View: showSaveToast(nowSaved) → pop up "Telah Disimpan"
```

---

## 9. Menghubungkan ke web / database

Halaman, ViewModel, use case, dan repository **tidak perlu diubah**. Langkahnya:

1. **Klien HTTP** (mis. `core/network/api_client.dart` dengan `dio` / `http`): base URL, token, penanganan error.
2. **Sesuaikan DTO** di `data/models` dengan JSON web (nama field ditandai `TODO(integrasi)`).
3. **Buat `Remote...DataSource`** di `data/datasources`, mis. `RemoteHistoryDataSource implements HistoryDataSource`,
   yang memanggil `ApiClient` dan memakai `HistoryItemDto.fromJson`.
4. **Ganti satu baris** di `core/di/app_providers.dart`:
   ```dart
   final historyDataSourceProvider = Provider<HistoryDataSource>((ref) => RemoteHistoryDataSource(apiClient));
   ```
5. Simpan token login (mis. `flutter_secure_storage`). Belum ada halaman *Log In*; tambahkan `login()` di
   `AuthRepository` + `AuthDataSource`, lalu pakai `redirect` go_router untuk melindungi halaman yang butuh login.

Offline-first (slide 8): bila nanti perlu cache lokal, gabungkan *remote* dan *lokal* di dalam repository impl
(baca lokal dulu, sinkron belakangan); halaman tidak tahu.

Usulan pemetaan ke endpoint (sesuaikan dengan API web):

| Method | Endpoint usulan |
|---|---|
| `AuthDataSource.isContactRegistered` | `GET /auth/check?contact=` |
| `AuthDataSource.sendVerificationCode` | `POST /auth/verification-codes` |
| `AuthDataSource.verifyCode` | `POST /auth/verification-codes/verify` |
| `AuthDataSource.register` | `POST /auth/register` |
| `TicketDataSource.createOrder` | `POST /orders` |
| `TicketDataSource.confirmPayment` | webhook pembayaran / `GET /orders/{id}/status` |
| `TicketDataSource.getPaidOrders` | `GET /orders?status=paid` |
| `AccessDataSource.verifyAccessCode` | `POST /access-codes/verify` |
| `HistoryDataSource.fetchItems` | `GET /collections` |
| `HistoryDataSource.fetchSavedIds` | `GET /me/saved-items` |
| `HistoryDataSource.toggleSaved` | `PUT` / `DELETE /me/saved-items/{id}` |
| `FeedbackDataSource.hasSubmittedToday` | `GET /feedback/today` |
| `FeedbackDataSource.submit` | `POST /feedback` |

Titik `TODO(integrasi)` yang sengaja dibiarkan di kode: timer pembayaran di `PaymentViewModel`
(ganti dengan cek status ke server), `TicketPricing` (harga dari server), `HistoryItem.imagePath` (URL foto),
dan nama field di semua DTO.

---

## 10. Resep: menambah fitur baru

Misalnya fitur "Peta Lantai" (`floor_plan`):

1. `features/floor_plan/domain/entities/` + `domain/repositories/floor_plan_repository.dart` (interface).
2. `domain/usecases/` hanya bila ada aturan bisnis.
3. `data/models/floor_plan_dto.dart`, `data/datasources/floor_plan_data_source.dart` + `dummy_floor_plan_data_source.dart`,
   `data/repositories/floor_plan_repository_impl.dart`.
4. `presentation/controllers/floor_plan_view_model.dart`: `Notifier<FloorPlanState>` + `NotifierProvider.autoDispose`.
5. `presentation/pages/floor_plan_page.dart` (`ConsumerWidget`) dan `widgets/`.
6. Daftarkan data source → repository → use case sebagai `Provider` di `core/di/app_providers.dart`.
7. Tambahkan rute di `core/router/app_router.dart` (+ konstanta di `AppRoutes`).
8. Tambahkan teks di **kedua** bahasa pada `core/l10n/app_strings.dart`.

---

## 11. Pengujian (`flutter test`)

| File | Lapisan | Isi |
|---|---|---|
| `auth_validators_test.dart` | domain | aturan nama, email, telepon, password |
| `usecases_test.dart` | domain | use case diuji dengan **repository palsu**, tanpa data dummy dan tanpa UI |
| `dto_test.dart` | data | JSON ⇄ DTO ⇄ entity |
| `repositories_test.dart` | data | repository impl + data source dummy |
| `view_models_test.dart` | presentation | ViewModel lewat `ProviderContainer`: alur daftar, booking, pembayaran + kode akses, histori, koleksi, bookmark, feedback |

Contoh mengganti repository dengan objek palsu (tanpa mengubah kode ViewModel):

```dart
final c = ProviderContainer(overrides: [
  historyRepositoryProvider.overrideWithValue(_FakeHistoryRepository()),
]);
```

---

## 12. Aturan agar arsitektur tetap rapi

**Lakukan**
* Halaman memanggil **ViewModel** (`ref.watch` untuk state, `ref.read(...notifier)` untuk aksi);
  ViewModel memanggil **use case / repository (abstrak)** lewat provider.
* Aturan bisnis di `domain/` (use case atau validator), bukan di `State` widget.
* State ViewModel **immutable** (`copyWith`).
* Teks tampilan lewat `lc.t('kunci')`; gaya teks lewat `AppTextStyles`; perpindahan halaman lewat `AppRoutes`.

**Hindari**
* `static` / global mutable untuk menyimpan data aplikasi (seperti `Session` dulu).
* Mengimpor `Dummy...` atau `...Impl` di luar `core/di/app_providers.dart`.
* ViewModel yang memegang `BuildContext` atau memanggil `Navigator` / `context.go` (navigasi tetap di halaman).
* `domain/` yang mengimpor `flutter/*`, data, atau presentation.
* `ref.watch` di luar `build`.

**Sengaja tetap di widget:** controller, animasi, shake, pesan error yang sedang tampil, tab aktif, navigasi
(state ephemeral, lihat bagian 5).

---

## 13. Pemetaan kode lama → baru

| Dulu | Sekarang |
|---|---|
| `Session.name` | `authViewModelProvider` (`AppUser?`) |
| `Session.orders`, pembuatan kode acak di `Order` | `TicketRepository` → `TicketDataSource` (`DummyTicketDataSource`) |
| `Session.isUnlocked` / `unlock()` / `ownsAccessCode()` | `AccessViewModel` + use case `VerifyAccessCode` |
| `Session.gateRequests` | `AccessState.gateRequests` (didengar dashboard lewat `ref.listenManual`) |
| `Session.hasFeedbackToday` / `markFeedbackSent()` | `FeedbackRepository` + `FeedbackViewModel` |
| `SavedItems` (static) | `HistoryRepository` + `savedItemsViewModelProvider` |
| `kHistoryItems`, `filterHistory` | `history_dummy_data.dart` (DTO) dan use case `FilterHistoryItems` |
| `DummyUsers`, `SignUpData` | `DummyAuthDataSource` dan `SignUpViewModel` |
| Regex & aturan di halaman daftar | `AuthValidators` + use case `SubmitContact`, `VerifyCode`, `RegisterUser` |
| `LanguageController` (ChangeNotifier) | `AppLocalizer` (nilai immutable) + `languageProvider` |
| `LanguageController.dash/body/title` | `AppTextStyles` (`core/theme`) |
| Terjemahan di dalam `LanguageController` | `core/l10n/app_strings.dart` |
| `ticket_data.dart` (semua dicampur) | `ticket_pricing.dart`, `core/utils/*`, `Order`, `TicketRepository` |
| `app_dialogs.dart` | `core/widgets/blur_dialog.dart`, `access_gate_dialog.dart`, `access_code_dialog.dart`, `info_dialog.dart` |
| `lib/screens/*_screen.dart` | `features/*/presentation/pages/*_page.dart` (class `*Screen` → `*Page`) |
| `provider` + `ChangeNotifier` + `MultiProvider` | `flutter_riverpod` + `Notifier` + `ProviderScope` |
| `Navigator.push / popUntil / pushAndRemoveUntil`, `slideRoute` | `go_router` (`context.go / push / pop`), `AppRoutes`, `_slidePage` |
| `app/app.dart`, `app/app_providers.dart` | `core/app.dart`, `core/di/app_providers.dart` |
| `collection_data.dart` | dihapus (sudah digantikan `history_data.dart` sejak update sebelumnya) |

---

## 14. Perubahan perilaku kecil (disengaja)

* **Kunci per akun memakai `id` akun**, bukan nama. Mendaftar ulang dengan nama yang sama dianggap akun baru.
* **Log Out menghapus akun aktif**; status kode akses ikut tidak berlaku.
* Tombol di halaman daftar, verifikasi, password, pemesanan, dan kode akses memakai **penjaga klik ganda** (`_busy`).
* Halaman Feedback dan Histori memiliki **tahap *loading* sangat singkat** saat data dimuat.
* Konfirmasi pembayaran yang dipanggil **dua kali** kini tidak menggandakan pesanan.
* Status bookmark kini **satu sumber** untuk daftar, Koleksi, dan detail, tanpa `setState` manual setelah kembali dari detail.
* **Alamat halaman** kini ada (go_router). Jika aplikasi dimuat ulang saat di halaman Pembayaran / Detail benda
  (data `extra` hilang), pengguna diarahkan ke halaman induknya.
* Kode verifikasi dimintakan lewat `AuthRepository.sendVerificationCode` (dummy: tidak melakukan apa-apa; kode benar tetap `111111`).
