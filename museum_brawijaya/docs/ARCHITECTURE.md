# Arsitektur Aplikasi: Feature-first + MVVM + Repository

Dokumen ini menjelaskan arsitektur yang dipakai aplikasi museum, kenapa dipilih,
dan cara bekerja dengannya sehari-hari.

---

## 1. Kenapa arsitektur ini?

| Masalah di kode lama | Akibatnya | Solusi |
|---|---|---|
| `PaymentScreen` memegang timer, hitung mundur, pencatatan tiket, navigasi, animasi, dan tampilan sekaligus | Sulit dibaca, sulit diuji, sulit diganti saat server datang | Logika → `PaymentViewModel`, data → `PaymentRepository`, tampilan → View |
| Dialog memanggil `Session.*` langsung (validasi kode, unlock) | Logika bisnis tersembunyi di widget; terkunci pada penyimpanan memori | Dialog hanya menampilkan; validasi lewat `AccessRepository` |
| Data dummy, model, dan status "simpan" dalam satu file dengan `static` global | Ganti ke server = bongkar semua layar | Model di `domain`, sumber data di `data` (Dummy / Remote) |
| Satu folder `widgets/` dan `screens/` untuk semua fitur | Makin besar makin sulit mencari | Dikelompokkan per **fitur** |

**Kenapa bukan Clean Architecture penuh?** Use case per aksi menambah banyak file
untuk aplikasi seukuran ini. Repository sudah cukup menjadi "pintu" ke server.
Jika nanti ada aturan bisnis rumit yang dipakai banyak layar, use case bisa
ditambahkan di folder `domain` tanpa mengubah yang lain.

**Kenapa MVVM, bukan MVP?** Flutter sudah reaktif: View cukup "mengamati"
ViewModel (`ChangeNotifier` + `Provider`). MVP butuh View memanggil presenter dan
presenter memanggil balik View, yang justru menambah kode.

---

## 2. Struktur folder

```
lib/
├── core/                       ← dipakai SEMUA fitur, tidak tahu fitur apa pun
│   ├── di/app_providers.dart       memilih implementasi Repository (Dummy/Remote)
│   ├── error/app_exception.dart    error standar dari lapisan data
│   ├── models/paged_result.dart    hasil daftar berhalaman
│   ├── network/api_client.dart     kontrak klien HTTP (belum ada implementasi)
│   ├── viewmodel/safe_change_notifier.dart   dasar semua ViewModel
│   └── widgets/app_dialog_frame.dart         kerangka dialog + tombol pil putih
│
├── features/
│   ├── access/        Kode Akses (gerbang fitur + kode tiket)
│   ├── auth/          Daftar/masuk (baru berisi dialog Informasi)
│   ├── account/       Akun yang sedang masuk (baru: nama)
│   ├── dashboard/     Beranda: kartu fitur, aturan penguncian, pop up gerbang
│   ├── ticket/        Pilih jenis tiket, form pemesanan, pembuatan pesanan
│   ├── payment/       Pembayaran Cash/QR → layar berhasil → Detail Tiket
│   └── history/        Lihat Histori + Koleksi (benda yang disimpan)
│       ├── domain/        model + kontrak Repository  (Dart murni)
│       ├── data/          implementasi Repository (Dummy, Remote), DTO
│       └── presentation/  ViewModel, layar, widget
│
├── data/ screens/ widgets/     ← kode lama yang belum dimigrasi
└── l10n/                       ← terjemahan (tetap)
```

Tiap fitur punya tiga lapis:

| Lapis | Isi | Boleh bergantung pada |
|---|---|---|
| `presentation` | View (screen/widget) + ViewModel | `domain`, `core` |
| `domain` | Model, enum, **interface** Repository | tidak ada (Dart murni) |
| `data` | Implementasi Repository, DTO, sumber data | `domain`, `core` |

> **Aturan emas:** `presentation` tidak pernah meng-import `data`.
> Ia hanya mengenal `interface` di `domain`. Implementasi disuntikkan lewat
> `core/di/app_providers.dart`.

---

## 3. Aliran data

```
 ┌────────────┐  aksi user    ┌───────────────┐   panggil    ┌──────────────────┐
 │    View    │ ────────────► │   ViewModel   │ ───────────► │ Repository       │
 │ (Widget)   │               │ (ChangeNotifier)             │ (interface)      │
 │            │ ◄──────────── │               │ ◄─────────── │                  │
 └────────────┘ context.watch └───────────────┘   hasil/     └────────┬─────────┘
   hanya tampilan   state UI     logika layar     Stream               │ implementasi
                                                                ┌──────┴───────┐
                                                                │ Dummy │Remote│
                                                                └──────────────┘
```

- **View**: menggambar state dan meneruskan aksi. Tidak ada `if` aturan bisnis.
  Hal yang memang milik UI tetap di View: `Navigator`, `AnimationController`,
  `TextEditingController`, haptic.
- **ViewModel**: memegang state layar (loading, error, tahap, hitung mundur),
  memanggil Repository, lalu `notifyListeners()`.
- **Repository**: satu-satunya yang tahu dari mana data berasal.

---

## 4. Penjelasan per fitur

### ticket
- `Order` (pesanan jadi) dan `OrderRequest` (isian user) adalah data murni di
  `domain`. `TicketRepository`: `getUnitPrice` dan `createOrder`. Server kelak
  yang menentukan total, kode akses, dan ID transaksi; versi dummy
  mengacaknya lokal (`dummy_order_codes.dart`).
- `BookingViewModel`: jumlah, jenis pembayaran, total harga, validasi
  (error + getar), dan pembuatan pesanan. `TextEditingController`, animasi,
  haptic, dan navigasi tetap di `SelfGuidedBookingScreen` (View).
- `OrdersScreen` hanya memilih jenis tiket (tanpa state/logika), jadi dipindah
  tanpa ViewModel. Tambahkan `OrdersViewModel` jika daftar tiket & harga nanti
  datang dari server.
- Catatan: teks harga di `app_strings.dart` ('mandiri_price' dsb.) masih
  tertulis tetap. Saat harga dari server, ubah menjadi template `{price}`.

### dashboard
- `DashboardFeature` (domain) menyimpan aturan penguncian: semua fitur selain
  "Beli Tiket" butuh kode akses (`requiresAccess`). Aturannya satu tempat.
- `DashboardViewModel`: `isLocked(fitur)`, aliran `gatePrompts` (permintaan
  pop up gerbang dari layar lain, lewat `AccessRepository.gateRequests`), dan
  pop up "kode akses telah digunakan" 3 detik.
- Tetap di View karena murni tampilan/UI: kartu geser (`PageController`),
  tab Home/Profil, menu samping dan animasinya, jeda 450 ms menunggu
  animasi pindah halaman, pop up Informasi, dan logout (navigasi).

### account
- `AccountRepository.displayName`. Dummy membungkus `Session.name`. Akan
  bertambah (login, daftar, profil) saat layar auth dimigrasi.

### payment
- `PaymentRepository.watchPayment(order)` → `Stream<PaymentStatus>`. Dummy: 10
  detik lalu `paid`. Server: polling atau WebSocket. Stream dipilih agar bisa
  dibatalkan bersih (Cancel/Back tidak mencatat tiket).
- `PaymentViewModel` mengelola tahap `waiting → panelEntering → panelCovering →
  completed` dan hitung mundur QR.
- `PaymentScreen` (View) hanya menjalankan animasi layar hijau dan melaporkan
  tiap tahap selesai ke ViewModel.
- Angka waktu dikumpulkan di `PaymentConfig`.

### access
- `AccessRepository` membungkus verifikasi kode, status terbuka, dan permintaan
  pop up gerbang. Dummy saat ini membungkus `Session` lama.
- `AccessGateViewModel`: state error, getar, dan loading verifikasi.
- `AccessCodeViewModel`: status "kode disalin" dan timer 3 detik.

### history
- `HistoryItem`/`HistoryCategory` di `domain`. Foto bisa nama file aset (dummy)
  **atau** URL (server): lihat `isNetworkImage`. Fungsi `filterHistory` (nama +
  kategori) juga di `domain` karena aturan murni tanpa Flutter.
- `HistoryRepository`: `getItems` (berhalaman + kategori + kata kunci),
  `getSavedItems` (menu Koleksi), `getSavedIds`, `toggleSaved`.
- `DummyHistoryRepository` memakai `dummy_history_data.dart` dan
  `InMemorySavedStore` (simpanan per akun, di memori). `RemoteHistoryRepository`
  + `HistoryItemDto` adalah **contoh pola** penyambungan ke server.
- `HistoryViewModel` melayani dua layar: Lihat Histori dan Koleksi
  (`savedOnly: true`). Belum dipakai layar mana pun; layar lama masih memakai
  `lib/data/history_data.dart` (shim) sampai dimigrasi.

---

## 5. Menyambungkan ke web yang sudah jadi

1. Buat `HttpApiClient implements ApiClient` (paket `http`/`dio`): base URL,
   token, decode JSON, ubah error HTTP menjadi `AppException`.
2. Cocokkan `CollectionItemDto.fromJson` dan endpoint di
   `RemoteCollectionRepository` dengan API yang ada.
3. Untuk fitur lain, tulis `RemotePaymentRepository` / `RemoteAccessRepository`
   dengan pola yang sama (implementasikan interface yang sudah ada).
4. Di `core/di/app_providers.dart`, ganti `Dummy…` dengan `Remote…`.

ViewModel dan layar **tidak perlu diubah**. Itulah gunanya Repository.

---

## 6. Cara menambah fitur baru

1. Buat `lib/features/<nama>/{domain,data,presentation}`.
2. `domain`: model + interface Repository.
3. `data`: `Dummy<Nama>Repository` dulu.
4. `presentation`: ViewModel (turunan `SafeChangeNotifier`) + layar.
5. Daftarkan Repository di `app_providers.dart`.
6. Layar membuat ViewModel dengan `ChangeNotifierProvider(create: ...)`.

## 7. Konvensi

- ViewModel tidak meng-import `package:flutter/material.dart` (tidak menyimpan
  `BuildContext`, tidak memanggil `Navigator`).
- Pesan ke user disimpan sebagai **kunci terjemahan** (mis. `'code_invalid'`),
  View yang menerjemahkan dengan `lc.t(...)`.
- Aksi async: ViewModel menangkap error dan menyimpannya sebagai state.
- Nama: `*_repository.dart` (interface), `dummy_*`/`remote_*` (implementasi),
  `*_view_model.dart`, `*_screen.dart`, `*_dialog.dart`.
- Pengujian: ViewModel bisa diuji dengan Repository palsu tanpa menjalankan UI.

## 8. Status migrasi

| Kode lama | Lokasi baru |
|---|---|
| `screens/payment_screen.dart` | `features/payment/presentation/` (file lama jadi *shim*) |
| `widgets/app_dialogs.dart` | `features/access/presentation/`, `features/auth/presentation/widgets/`, `core/widgets/app_dialog_frame.dart` (file lama jadi *shim*) |
| `screens/booking_screen.dart`, `screens/orders_screen.dart` | `features/ticket/presentation/` (file lama jadi *shim*) |
| `screens/dashboard_screen.dart` | `features/dashboard/presentation/` (file lama jadi *shim*) |
| `data/ticket_data.dart` | `Order`, `PayType`, `MinOneFormatter` → `features/ticket/`; `Session` & fungsi format masih di sini |
| `data/history_data.dart` | `features/history/{domain,data}` (file lama jadi *shim*) |

*Shim* = file lama yang isinya hanya `export` ke lokasi baru, supaya file lain
yang belum dimigrasi tetap bisa compile. Hapus setelah semua import diperbarui.
Yang masih tersisa dan perlu dimigrasi: `Session`/`ticket_data.dart`,
layar histori & koleksi, detail tiket, feedback, dan auth.
