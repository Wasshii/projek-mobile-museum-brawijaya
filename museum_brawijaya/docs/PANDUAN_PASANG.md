# Panduan Memasang Hasil Refactor

Zip ini hanya **menambah dan menimpa** file; tidak menghapus apa pun.

1. **Backup** proyek (copy folder atau `git commit`).
2. Ekstrak zip di **root proyek** (folder yang berisi `pubspec.yaml`), pilih *timpa*.
   Terminal: `unzip -o museum_refactor_mvvm.zip`
   File lama yang ditimpa:
   `lib/main.dart`, `lib/data/ticket_data.dart`, `lib/data/history_data.dart`,
   `lib/screens/{payment,booking,orders,dashboard}_screen.dart`, `lib/widgets/app_dialogs.dart`,
   `test/widget_test.dart`.
   Kecuali `main.dart` dan `ticket_data.dart`, isinya kini hanya penerus (`export`)
   ke `lib/features/`. Jika `main.dart`/`ticket_data.dart` Anda sudah Anda ubah
   sendiri, gabungkan manual (lihat catatan di tiap file).
3. **Hapus sisa dari zip versi pertama** (jika pernah dipasang):
   `lib/features/collection/` dan `lib/data/collection_data.dart`.
4. Tidak ada dependency baru di `pubspec.yaml`.
5. `flutter analyze`, `flutter test`, lalu `flutter run -d chrome`.

## Uji manual tahap ini
- Dashboard → Beli Tiket → Beli (Tiket Mandiri).
- Kirim form kosong: jumlah & pembayaran berwarna error, input bergetar.
- Ketik 0 (jadi 1), ketik 5: total berubah menjadi Rp 50.000 dengan animasi.
- Pilih Tunai/QR → Lanjut → pop up konfirmasi → Pembayaran (alur seperti sebelumnya).

## Uji manual dashboard
- Buka dashboard tanpa kode akses: kartu Histori/Masukan/Denah dan menu Koleksi
  memunculkan gerbang kode akses; Beli Tiket langsung terbuka.
- Setelah bayar dan menekan Kembali di Detail Tiket: gerbang muncul sendiri.
- Masukkan kode valid: pop up "Kode akses telah digunakan" 3 detik, lalu semua fitur terbuka.
- Daftar akun baru: pop up Informasi muncul setelah dashboard terbuka.
