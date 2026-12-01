import 'package:museum_brawijaya/features/history/data/models/history_item_dto.dart';

/// ============ DATA DUMMY LIHAT HISTORI (sementara, sebelum ada server) ============
///
/// CARA MENAMBAH BENDA BARU:
///  1. Taruh fotonya di folder  assets/images/history/
///  2. Tambahkan satu baris HistoryItemDto(...) di daftar kDummyHistoryItems di bawah
///     (category diisi: currency / weapon / vehicle / uniform / map / instrument / statue / event).
///
/// Nama file foto harus SAMA PERSIS dengan yang ditulis di kode
/// (huruf besar/kecil berpengaruh di Android, jangan pakai spasi).

const List<HistoryItemDto> kDummyHistoryItems = [
  // ---------------- Kendaraan ----------------
  HistoryItemDto(id: 'veh_01', name: 'Mobil De Soto Custom', category: 'vehicle', year: 1948, image: 'mobil_de_soto.jpg'),
  HistoryItemDto(id: 'veh_02', name: 'Perahu Penyeberangan Sungai', category: 'vehicle', year: 1947, image: 'perahu.jpg'),
  HistoryItemDto(id: 'veh_03', name: 'Jeep Willys Perjuangan', category: 'vehicle', year: 1946, image: 'jeep_willys.jpg'),
  HistoryItemDto(id: 'veh_04', name: 'Sepeda Onthel Kurir', category: 'vehicle', year: 1945, image: 'sepeda_onthel.jpg'),
  HistoryItemDto(id: 'veh_05', name: 'Motor BSA Pengawal', category: 'vehicle', year: 1949, image: 'motor_bsa.jpg'),

  // ---------------- Mata Uang ----------------
  HistoryItemDto(id: 'cur_01', name: 'Uang ORI Satu Rupiah', category: 'currency', year: 1946, image: 'ori_1_rupiah.jpg'),
  HistoryItemDto(id: 'cur_02', name: 'Uang ORI Lima Rupiah', category: 'currency', year: 1946, image: 'ori_5_rupiah.jpg'),
  HistoryItemDto(id: 'cur_03', name: 'Uang ORI Sepuluh Rupiah', category: 'currency', year: 1945, image: 'ori_10_rupiah.jpg'),
  HistoryItemDto(id: 'cur_04', name: 'Uang Daerah Malang', category: 'currency', year: 1947, image: 'uang_daerah.jpg'),

  // ---------------- Senjata ----------------
  HistoryItemDto(id: 'wpn_01', name: 'Bambu Runcing', category: 'weapon', year: 1945, image: 'bambu_runcing.jpg'),
  HistoryItemDto(id: 'wpn_02', name: 'Senapan Lee-Enfield', category: 'weapon', year: 1944, image: 'lee_enfield.jpg'),
  HistoryItemDto(id: 'wpn_03', name: 'Pistol Revolver Pejuang', category: 'weapon', year: 1946, image: 'revolver.jpg'),
  HistoryItemDto(id: 'wpn_04', name: 'Granat Tangan Rakitan', category: 'weapon', year: 1947, image: 'granat.jpg'),
  HistoryItemDto(id: 'wpn_05', name: 'Klewang Pasukan Rakyat', category: 'weapon', year: 1945, image: 'klewang.jpg'),
  HistoryItemDto(id: 'wpn_06', name: 'Senapan Mesin Ringan', category: 'weapon', year: 1948, image: 'senapan_mesin.jpg'),

  // ---------------- Dokumen ----------------
  HistoryItemDto(id: 'doc_01', name: 'Surat Perjanjian Gencatan Senjata', category: 'map', year: 1947, image: 'surat_perjanjian.jpg'),
  HistoryItemDto(id: 'doc_02', name: 'Surat Perintah Siasat', category: 'map', year: 1948, image: 'surat_perintah.jpg'),
  HistoryItemDto(id: 'doc_03', name: 'Peta Pertahanan Malang', category: 'map', year: 1947, image: 'peta_pertahanan.jpg'),
  HistoryItemDto(id: 'doc_04', name: 'Piagam Penghargaan Pejuang', category: 'map', year: 1950, image: 'piagam.jpg'),

  // ---------------- Alat Komunikasi ----------------
  HistoryItemDto(id: 'com_01', name: 'Alat Komunikasi TKR', category: 'event', year: 1946, image: 'komunikasi_tkr.jpg'),
  HistoryItemDto(id: 'com_02', name: 'Telepon Lapangan', category: 'event', year: 1946, image: 'telepon_lapangan.jpg'),
  HistoryItemDto(id: 'com_03', name: 'Radio Pemancar Perjuangan', category: 'event', year: 1947, image: 'radio_pemancar.jpg'),
  HistoryItemDto(id: 'com_04', name: 'Mesin Morse Sandi', category: 'event', year: 1948, image: 'mesin_morse.jpg'),
  HistoryItemDto(id: 'com_05', name: 'Mesin Ketik Sekretariat', category: 'event', year: 1949, image: 'mesin_ketik.jpg'),
];
