# Museum Brawijaya Mobile

Aplikasi mobile (Flutter) untuk pengunjung Museum Brawijaya.

## 1. Nama Project dan Anggota

**Nama project:** Museum Brawijaya Mobile

| Nama | NIM | Kelas | Peran |
|---|---|---|---|
| Fernanda Ichiro Gastiadirrijal Setiawan | 2531407111043 | T3E | Pengembang utama aplikasi mobile (arsitektur, UI/UX, logika bisnis, integrasi API, pengujian otomatis) |
| Dwi Kurniawan | 2531407111033 | T3E | UI evaluator / QA (evaluasi UI/UX dan pengujian fungsional) |

Repository backend: <https://github.com/Wasshii/pbl-museum-brawijaya.git>

## 2. Deskripsi dan Tujuan

Aplikasi untuk pengunjung Museum Brawijaya: memesan tiket, melihat koleksi sejarah, memberi ulasan, dan bertanya kepada asisten AI tentang informasi museum.

## 3. Daftar Fitur

**Sudah tersedia**
- Daftar dan login dengan email (verifikasi kode, verifikasi dua langkah, lupa kata sandi, ganti email penautan)
- Pemesanan tiket Mandiri / Guide (Cash / QRIS) dengan invoice dan kode akses
- Riwayat tiket
- Koleksi sejarah dan koleksi tersimpan
- Ulasan dengan foto dan balasan admin
- **Chatbot AI** (saran pertanyaan, jawaban, like / dislike, sesi baru)
- Notifikasi push
- Dua bahasa (Indonesia / English)
- Sesi login tersimpan aman di perangkat

**Masih dalam pengembangan**
- Denah lokasi (Floor Plan): saat ini masih halaman placeholder "segera hadir"
- Ganti password langsung dari halaman akun (saat ini hanya tersedia lewat alur lupa kata sandi)

## 4. Arsitektur Pemrograman

**Feature-first + MVVM + Repository** (lapisan *presentation, domain, data* ala Clean Architecture ringan), manajemen state **Riverpod 3**, navigasi **go_router**.

```
lib/
├── main.dart
├── core/            tema, router (go_router), jaringan (ApiClient), DI (app_providers),
│                    l10n, sesi, utilitas, widget bersama
└── features/<fitur>/
    ├── presentation/   pages + widgets (View) dan controllers (ViewModel: Riverpod Notifier)
    ├── domain/         entities, repositories (kontrak), usecases, validators
    └── data/           datasources (remote / dummy), models (DTO), repositories (implementasi)
```

Fitur yang ada: `access`, `account`, `auth`, `chatbot`, `dashboard`, `feedback`, `history`, `onboarding`, `presence`, `profile`, `push`, `ticket`.

Alur: **View** > **ViewModel** (state, tanpa `BuildContext`) > **Repository** (kontrak di domain) > **DataSource** (REST API atau dummy). View tidak memanggil API langsung. Detail lengkap: [`docs/ARSITEKTUR.md`](docs/ARSITEKTUR.md).

## 5. Database dan AI

Aplikasi tidak menyentuh database langsung; semua data lewat **REST API backend**. Backend dan database berjalan di **Railway**, sedangkan frontend web di **Vercel**.

**Chatbot AI (LLM + RAG di backend)**
- Model: **Gemini 3.1 Flash-Lite** (Google), dipanggil lewat Gemini API REST. Nama model diatur lewat variabel lingkungan `GEMINI_MODEL`; model embedding: `gemini-embedding-001` (768 dimensi)
- Endpoint: `POST /api/mobile/chatbot/ask`, serta `GET /api/mobile/chatbot/suggestions` dan `POST /api/mobile/chatbot/feedback` (hanya untuk pengunjung yang login; batas 12 pertanyaan per akun per menit)
- API Key hanya ada di server, tidak pernah di aplikasi
- **Sumber pengetahuan:** tabel `chatbot_faq` di MySQL (kumpulan tanya-jawab seputar tiket, lokasi, fasilitas, dan penggunaan aplikasi; berkas awal `backend/data/chatbot_faq.json` berisi 50 entri). Data pengunjung dan keuangan tidak pernah dikirim ke Gemini
- **Alur satu pertanyaan:**
  1. Pertanyaan sensitif atau upaya mengubah aturan (kata sandi, API key, SQL, *jailbreak*) langsung ditolak
  2. Pencarian Q&A paling mirip: mode *semantik* (embedding Gemini + kemiripan cosine, top-4, skor minimum 0,62), atau mode *leksikal* (kata kunci) bila kunci Gemini belum diisi atau embedding belum dibuat
  3. Skor di bawah ambang: ditolak disertai saran pertanyaan lain
  4. Skor cukup: Gemini menyusun jawaban hanya dari Q&A yang ditemukan; bila Gemini gagal, jawaban tersimpan dipakai langsung
- Respons berisi status `answered` / `rejected`, teks jawaban, saran pertanyaan, dan `faq_id`

## 6. Panduan Menjalankan

**Prasyarat:** Flutter 3.47.5 (stable, revision `6a19cca564`), Dart 3.13.4, DevTools 2.60.0. Backend harus berjalan jika tidak memakai mode dummy (lihat README backend).

```bash
flutter pub get

# Emulator Android (backend lokal di port 5000)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000

# HP asli (satu Wi-Fi dengan komputer)
flutter run --dart-define=API_BASE_URL=http://IP_KOMPUTER:5000

# Tanpa server (data dummy)
flutter run --dart-define=USE_DUMMY=true

# Tes
flutter test

# APK release (bawaan: backend Railway)
flutter build apk --release
# atau tentukan alamat backend sendiri
flutter build apk --release --dart-define=API_BASE_URL=https://pbl-museum-brawijaya-production.up.railway.app
```

Alamat backend bila `API_BASE_URL` tidak diisi:
- Build release: `https://pbl-museum-brawijaya-production.up.railway.app`
- Debug Android emulator: `http://10.0.2.2:5000`
- Debug Chrome / web: `http://localhost:5000`

**Firebase (notifikasi push):** letakkan `google-services.json` di `android/app/` (batasi API key di Google Cloud).

## 7. Daftar Library

Dari `pubspec.yaml`:

| Library | Versi |
|---|---|
| `flutter_riverpod` | ^3.5.0 |
| `go_router` | ^18.1.4 |
| `google_fonts` | ^6.2.1 |
| `qr_flutter` | ^4.1.0 |
| `share_plus` | ^10.1.4 |
| `image_picker` | ^1.1.2 |
| `http` | ^1.2.2 |
| `http_parser` | ^4.0.2 |
| `flutter_secure_storage` | ^9.2.2 |
| `firebase_core` | ^3.8.1 |
| `firebase_messaging` | ^15.1.6 |

Dev dependencies: `flutter_test` (SDK Flutter), `flutter_lints` ^4.0.0.

## 8. Screenshot

[Belum ada file screenshot di repository. Tambahkan ke `docs/screenshots/` lalu tautkan di sini: layar awal, daftar, Dashboard, Orders, invoice berhasil / dibatalkan, Riwayat Tiket, Koleksi, Ulasan, Chatbot AI.]

## 9. Pembagian Tugas

| Anggota | Kontribusi |
|---|---|
| Fernanda Ichiro Gastiadirrijal Setiawan | Merancang arsitektur aplikasi (Feature-first + MVVM + Repository) serta konfigurasi Riverpod dan `go_router`; mengimplementasikan seluruh antarmuka (UI/UX) dan lokalisasi dua bahasa (Indonesia dan Inggris); membangun logika bisnis, *state management*, dan integrasi REST API untuk fitur utama (autentikasi dan keamanan akun, pemesanan tiket dan pembayaran, riwayat tiket, koleksi sejarah, ulasan pengunjung, chatbot AI, notifikasi push FCM); menyusun pengujian otomatis (unit dan widget testing) |
| Dwi Kurniawan | Evaluasi tampilan (UI/UX review): kesesuaian desain, tata letak, dan kenyamanan di berbagai ukuran layar; pengujian fungsional (QA / manual testing) pada seluruh alur fitur untuk menemukan bug dan kendala sebelum rilis |

## Pengujian

Project memiliki 90 kasus uji di folder `test/` (validator, use case, DTO, repository, view model, akses, riwayat tiket, ulasan, dan keamanan autentikasi). Jalankan dengan `flutter test`.
