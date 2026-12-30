---
description: PRINSIP FINNESIA (DINAMIS) — satu fitur untuk banyak usaha, perbedaan jadi opsi dari backoffice, kasir membaca opsi dan tidak mengunci aturan
tools: "*"
alwaysApply: true
paths:
  - "**/*.dart"
  - "**/*.yaml"
  - "**/*.arb"
  - "**/*.md"
---

# PRINSIP FINNESIA: DINAMIS

> **Satu fitur melayani banyak kebutuhan. Yang berbeda antar usaha adalah opsi, bukan aturan mati.**
> Kasir ini dipakai laundry, kedai kopi, klinik, bengkel, dan toko dengan build yang sama.

Bila aturan desain lain bertentangan, prinsip ini yang menang. Keamanan, integritas data, dan aturan
git tetap berlaku.

---

## 1. Peran Kasir

Opsi **diatur di backoffice dan dikirim server**. Tugas kasir membaca dan menjalankannya.

- Jangan menulis aturan usaha sebagai konstanta di Dart bila usaha lain bisa membutuhkan nilai berbeda.
  Belum ada opsinya di server → laporkan sebagai kebutuhan backend, jangan dikunci di kasir.
- Dilarang bercabang menurut nama perusahaan, ID tenant, atau bidang usaha. Bercabang hanya menurut opsi,
  add-on, atau izin yang dikirim server.
- Tempat berlaku (semua, cabang tertentu, outlet tertentu) diputuskan server. Kasir tidak menebaknya.
- Pengaturan lokal hanya untuk perangkat: printer, layar, pairing.

## 2. Tanpa Duplikat

- Perluas layar, controller, dan port yang ada sebelum membuat yang baru.
- Orang tetap Kontak, barang tetap Produk, potongan harga tetap Promo. Kasir tidak membuat versi kedua.
- Izin baru hanya bila ada kasus nyata seseorang boleh melakukan yang satu tetapi tidak yang lain.

## 3. Bisa Beberapa

Yang bisa dipasang perusahaan (formulir, promo, program, metode pembayaran, templat) diterima dan
ditampilkan sebagai daftar: nol, satu, atau beberapa. Jangan mengambil elemen pertama lalu mengabaikan sisanya.

## 4. Isian dan Teks

- Angka diisi bebas. Jangka waktu = angka + satuan. Tombol nominal cepat boleh ada sebagai jalan pintas,
  selama isian bebasnya tetap tersedia.
- Nama yang diatur perusahaan (langkah, satuan poin, saluran) ditampilkan dari data, bukan dari `.arb`.
- Teks bawaan netral; tidak memakai istilah satu bidang usaha.

## 5. Opsi Baru dan Aplikasi Lama

Tablet sering memakai versi lama, sementara opsi baru sudah aktif di server.

- Opsi yang tidak dikirim server → pakai bawaan yang sama dengan server.
- Nilai opsi yang tidak dikenal → jangan crash dan jangan diam-diam dianggap nilai lain. Bila memengaruhi
  uang atau stok, tolak aksinya dengan pesan yang jelas.

## 6. Batas

- **Tetap satu aturan:** integritas data, pembukuan, keamanan, penguncian tenant, dan batas teknis seperti
  aksi yang hanya bisa saat online. Sebutkan alasannya.
- **Bukan opsi:** saklar untuk menutupi fitur yang belum selesai, atau pilihan tanpa kasus pemakaian.
- Jangan bertanya "A atau B?" ke user untuk hal yang bisa jadi opsi.

## 7. Daftar Periksa

- [ ] Fitur yang ada sudah dicek, dan yang dipakai ulang disebutkan.
- [ ] Tidak ada aturan usaha yang dikunci di Dart.
- [ ] Tidak ada cabang menurut perusahaan atau bidang usaha.
- [ ] Yang bisa dipasang ditangani sebagai daftar.
- [ ] Opsi absen dan nilai yang tidak dikenal sudah ditangani.
- [ ] Minimal tiga jenis usaha berbeda bisa memakainya tanpa mengubah kode.
