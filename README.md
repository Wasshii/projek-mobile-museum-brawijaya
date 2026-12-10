# Museum Brawijaya Mobile

Aplikasi mobile berbasis Flutter untuk pengunjung Museum Brawijaya. Melalui aplikasi ini pengunjung dapat memesan tiket, menjelajahi koleksi sejarah, menulis ulasan, dan bertanya kepada asisten AI tentang informasi museum.

Proyek ini dikembangkan untuk mata kuliah Pemrograman Mobile. Aplikasi terhubung dengan web admin dan backend Express.js (database MySQL) yang dibangun pada mata kuliah Framework, sehingga data pengunjung mobile dapat dipantau dari web.

## Ringkasan

Museum Brawijaya Mobile menghubungkan pengunjung dengan layanan museum dari ponsel. Aplikasi tidak menyentuh database secara langsung: seluruh data diambil lewat REST API backend yang berjalan di Railway, sementara panel admin web di-deploy di Vercel. Pengunjung yang sudah membeli tiket menerima kode akses untuk membuka fitur koleksi, histori, dan ulasan.

Repository backend dan web admin: https://github.com/Wasshii/pbl-museum-brawijaya.git (petunjuk menjalankan backend ada di README repository tersebut).

## Fitur

**Akun dan keamanan.** Pendaftaran dan login memakai email dengan verifikasi kode. Tersedia verifikasi dua langkah, pemulihan akun lewat lupa kata sandi, dan penggantian email yang tertaut ke akun. Sesi login disimpan dengan aman di perangkat.

**Tiket.** Pengunjung memesan tiket Mandiri atau Guide dengan pembayaran Cash atau QRIS. Setiap pemesanan menghasilkan invoice dan kode akses, dan semua pesanan dapat dilihat kembali di riwayat tiket.

**Koleksi sejarah.** Pengunjung dapat menjelajahi koleksi museum dan menyimpan koleksi favorit.

**Ulasan.** Pengunjung dapat menulis ulasan dengan foto dan membaca balasan dari admin.

**Chatbot AI.** Asisten menjawab pertanyaan seputar museum, menyediakan saran pertanyaan, menerima penilaian suka atau tidak suka pada jawaban, dan dapat memulai sesi percakapan baru.

**Lainnya.** Notifikasi push, dua bahasa (Indonesia dan Inggris), dan penyimpanan sesi yang aman.

## Teknologi

Aplikasi ditulis dengan Flutter 3.47.5 (stable, revision `6a19cca564`) dan Dart 3.13.4, dengan DevTools 2.60.0.

Library utama sesuai `pubspec.yaml`:

- `flutter_riverpod` ^3.5.0 untuk manajemen state dan dependency injection
- `go_router` ^18.1.4 untuk navigasi
- `google_fonts` ^6.2.1 untuk font
- `qr_flutter` ^4.1.0 untuk menampilkan kode QR
- `share_plus` ^10.1.4 untuk berbagi konten
- `image_picker` ^1.1.2 untuk memilih foto ulasan
- `http` ^1.2.2 dan `http_parser` ^4.0.2 untuk permintaan ke API
- `flutter_secure_storage` ^9.2.2 untuk menyimpan sesi login
- `firebase_core` ^3.8.1 dan `firebase_messaging` ^15.1.6 untuk notifikasi push

Dependensi pengembangan: `flutter_test` (SDK Flutter) dan `flutter_lints` ^4.0.0.

Di sisi server, backend memakai Express.js dan MySQL, di-host di Railway. Chatbot memakai Gemini 3.1 Flash-Lite dari Google.

## Arsitektur

Aplikasi memakai pola Feature-first, MVVM, dan Repository (Clean Architecture versi ringan). Kode dibagi per fitur, dan tiap fitur dipisah menjadi tiga lapisan.

Lapisan presentation berisi halaman dan widget sebagai View, serta controller sebagai ViewModel berbentuk Notifier Riverpod. ViewModel memegang state dan tidak memakai `BuildContext`. Lapisan domain berisi entity, kontrak repository, use case, dan validator, ditulis dengan Dart murni. Lapisan data berisi implementasi repository, data source (remote atau dummy), dan model DTO yang mengubah JSON menjadi entity.

Alur data berjalan dari View ke ViewModel, ke Repository, lalu ke DataSource yang memanggil REST API. View tidak pernah memanggil API langsung. Seluruh lapisan dirakit di `lib/core/di/app_providers.dart`, sehingga mengganti data source remote dengan dummy tidak mengubah kode di lapisan lain.

```
lib/
  main.dart
  core/            tema, router, jaringan (ApiClient), DI, l10n, sesi, utilitas, widget bersama
  features/<fitur>/
    presentation/  pages, widgets, controllers (ViewModel)
    domain/        entities, repositories (kontrak), usecases, validators
    data/          datasources, models (DTO), repositories (implementasi)
```

Penjelasan lengkap tersedia di [docs/ARSITEKTUR.md](docs/ARSITEKTUR.md).

## Chatbot AI

Chatbot menggunakan LLM dengan teknik RAG (Retrieval-Augmented Generation) yang seluruhnya berjalan di backend, sehingga API Key tidak pernah berada di aplikasi. Aplikasi memanggil tiga endpoint: `POST /api/mobile/chatbot/ask` untuk bertanya, `GET /api/mobile/chatbot/suggestions` untuk saran pertanyaan, dan `POST /api/mobile/chatbot/feedback` untuk penilaian jawaban. Endpoint ini hanya dapat diakses pengunjung yang sudah login, dengan batas 12 pertanyaan per akun setiap menit.

Sumber pengetahuannya adalah tabel `chatbot_faq` di MySQL, berisi tanya-jawab seputar tiket, lokasi, fasilitas, dan penggunaan aplikasi (berkas awal berisi 50 entri). Data pengunjung dan keuangan tidak pernah dikirim ke Gemini.

Setiap pertanyaan diproses dengan alur berikut:

1. Pertanyaan sensitif atau yang berusaha mengubah aturan sistem (meminta kata sandi, API key, perintah SQL, atau jailbreak) langsung ditolak.
2. Sistem mencari entri tanya-jawab yang paling mirip. Pada mode semantik, pencarian memakai embedding Gemini (`gemini-embedding-001`, 768 dimensi) dan kemiripan cosine, mengambil empat entri teratas dengan skor minimum 0,62. Bila kunci Gemini belum diisi atau embedding belum dibuat, sistem memakai mode leksikal berbasis kata kunci.
3. Bila skor di bawah ambang, pertanyaan ditolak dan sistem menyarankan pertanyaan lain yang relevan.
4. Bila skor cukup, Gemini menyusun jawaban hanya dari entri yang ditemukan. Jika Gemini gagal, jawaban tersimpan dipakai apa adanya.

Respons backend memuat status `answered` atau `rejected`, teks jawaban, daftar saran, dan `faq_id`.

## Memulai

### Prasyarat

- Flutter 3.47.5 dan Dart 3.13.4
- Android Studio atau emulator Android, atau ponsel Android dengan mode pengembang aktif
- Backend yang berjalan (lihat README pada repository backend), kecuali memakai mode dummy

### Instalasi

```bash
flutter pub get
```

### Menjalankan

Emulator Android dengan backend lokal di port 5000:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

Ponsel asli yang satu jaringan Wi-Fi dengan komputer. Ganti `IP_KOMPUTER` dengan alamat IP komputer yang menjalankan backend (di Windows dapat dilihat dengan perintah `ipconfig`):

```bash
flutter run --dart-define=API_BASE_URL=http://IP_KOMPUTER:5000
```

Tanpa server, memakai data dummy:

```bash
flutter run --dart-define=USE_DUMMY=true
```

### Membuat APK release

```bash
flutter build apk --release
```

Bila `API_BASE_URL` tidak diisi, build release otomatis memakai backend produksi di Railway (`https://pbl-museum-brawijaya-production.up.railway.app`).

## Konfigurasi

**Alamat backend.** Ditentukan lewat `--dart-define=API_BASE_URL`. Jika tidak diisi, alamat bawaan bergantung pada mode: build release memakai backend Railway, debug di emulator Android memakai `http://10.0.2.2:5000`, dan debug di Chrome memakai `http://localhost:5000`.

**Mode dummy.** `--dart-define=USE_DUMMY=true` mengganti semua data source remote dengan data lokal sehingga aplikasi dapat dicoba tanpa server.

**Batas waktu permintaan.** Permintaan biasa 15 detik, jawaban chatbot 40 detik, dan unggah foto ulasan 60 detik. Nilainya diatur di `lib/core/network/api_config.dart`.

**Firebase (notifikasi push).** Letakkan `google-services.json` di `android/app/`, lalu batasi API key-nya di Google Cloud. Di sisi backend, notifikasi hanya aktif bila akun layanan Firebase sudah diatur lewat variabel lingkungan; jika belum, backend tetap berjalan tanpa mengirim notifikasi.

## Pengujian

Proyek memiliki 90 kasus uji di folder `test/` yang mencakup validator, use case, DTO, repository, view model, kode akses, riwayat tiket, ulasan, dan keamanan autentikasi.

```bash
flutter test
```

## Pemecahan Masalah

**Aplikasi tidak bisa terhubung ke backend di emulator.** Emulator Android tidak mengenali `localhost` komputer Anda; gunakan `10.0.2.2` sebagai alamat komputer, dan pastikan backend berjalan di port 5000.

**Ponsel asli tidak bisa terhubung.** Pastikan ponsel dan komputer berada di Wi-Fi yang sama dan `API_BASE_URL` berisi IP komputer, bukan `localhost`.

**Ingin mencoba tampilan tanpa server.** Jalankan dengan `--dart-define=USE_DUMMY=true`.

**Chatbot lama menjawab atau menolak.** Jawaban AI diberi waktu hingga 40 detik. Chatbot juga dibatasi 12 pertanyaan per akun setiap menit, dan menolak pertanyaan yang tidak berkaitan dengan informasi museum.

**Notifikasi push tidak muncul.** Periksa bahwa `google-services.json` sudah ada di `android/app/` dan akun layanan Firebase sudah diatur di backend.

## Status dan Rencana Pengembangan

Dua fitur masih dalam pengembangan. Pertama, denah lokasi museum, yang saat ini menampilkan halaman placeholder "segera hadir". Kedua, penggantian kata sandi langsung dari halaman akun; untuk sementara kata sandi hanya dapat diubah lewat alur lupa kata sandi.

## Struktur Repository

```
android/, ios/     konfigurasi platform
assets/            gambar koleksi dan histori
docs/              dokumentasi arsitektur dan panduan
lib/               kode aplikasi (core dan features)
test/              pengujian otomatis
pubspec.yaml       dependensi
```

## Tim

Pengembangan dikerjakan oleh dua anggota kelas T3E.

**Fernanda Ichiro Gastiadirrijal Setiawan (NIM 2531407111043)** merancang arsitektur aplikasi serta konfigurasi Riverpod dan go_router. Ia mengimplementasikan seluruh antarmuka dan lokalisasi dua bahasa, membangun logika bisnis, state management, dan integrasi REST API untuk fitur utama (autentikasi dan keamanan akun, pemesanan tiket dan pembayaran, riwayat tiket, koleksi sejarah, ulasan, chatbot AI, dan notifikasi push FCM), serta menyusun pengujian otomatis.

**Dwi Kurniawan (NIM 2531407111033)** melakukan evaluasi tampilan (UI/UX review) untuk memastikan kesesuaian desain, tata letak, dan kenyamanan penggunaan di berbagai ukuran layar, serta pengujian fungsional (quality assurance atau manual testing) pada seluruh alur fitur untuk menemukan bug dan kendala sebelum rilis.
