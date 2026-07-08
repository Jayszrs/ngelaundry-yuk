# LaundryKasir Pro - Project Notes

## Ringkasan Aplikasi

LaundryKasir Pro adalah aplikasi kasir laundry offline-first berbasis Flutter dan SQLite lokal. Aplikasi mendukung dua role: Admin dan Kasir. Data login, pelanggan, layanan, kategori, transaksi, item order, pembayaran, pengaturan toko, dan audit log tersimpan di database lokal.

## Struktur Folder

- `lib/core`: tema, warna, konstanta, formatter, validator, generator invoice.
- `lib/backend/database`: helper database SQLite, schema tabel, seed data.
- `lib/backend/models`: model mapping SQLite.
- `lib/backend/repositories`: CRUD dan query laporan.
- `lib/backend/services`: auth, invoice, report, backup/export.
- `lib/frontend/auth`: splash dan login.
- `lib/frontend/admin`: dashboard admin, kasir, layanan, kategori, semua order, laporan, setting, audit log.
- `lib/frontend/cashier`: dashboard kasir, pelanggan, create order, detail, invoice, payment, history.
- `lib/frontend/shared`: widget dan navigasi reusable.

## Flow Aplikasi

1. Splash membuka database dan menjalankan seed saat install pertama.
2. User login dengan akun lokal SQLite.
3. Role `admin` masuk ke dashboard admin.
4. Role `cashier` masuk ke dashboard kasir dengan bottom navigation.
5. Kasir memilih/menambah pelanggan, membuat order, sistem menghitung total dan membuat invoice otomatis.
6. Kasir mencatat pembayaran; status menjadi `Belum Dibayar`, `DP`, atau `Lunas`.
7. Admin dapat melihat laporan, semua transaksi, audit log, setting toko, kasir, kategori, dan layanan.

## Database Schema

Tabel utama:

- `users`: akun admin/kasir, password hash, role, status aktif.
- `customers`: data pelanggan.
- `service_categories`: kategori laundry.
- `services`: layanan, unit, harga, estimasi.
- `laundry_orders`: invoice, status, subtotal, diskon, pajak, total, pembayaran.
- `order_items`: detail item laundry per order.
- `payments`: riwayat pembayaran.
- `settings`: profil toko, pajak, invoice, estimasi.
- `audit_logs`: aktivitas user.

## Role dan Permission

- Admin: kelola kasir, layanan, kategori, semua order, laporan, pengaturan toko, audit log.
- Kasir: tambah pelanggan, buat order, lihat riwayat order sendiri, update status order, catat pembayaran, lihat invoice.

## Fitur yang Sudah Selesai

- SQLite lokal dengan `sqflite` dan `sqflite_common_ffi` untuk desktop.
- Seed admin `admin/admin123` dan kasir demo `kasir/kasir123`.
- Hash password lokal SHA-256 dengan salt sederhana.
- Theme biru muda, putih, navy, dan font family `JakartaSans` sebagai fallback.
- CRUD pelanggan.
- CRUD kasir.
- CRUD kategori dan layanan.
- Pembuatan order multi-item.
- Hitung subtotal, diskon nominal, pajak, grand total.
- Invoice otomatis `INV-YYYYMMDD-0001`.
- Invoice preview siap screenshot/print.
- Pembayaran dan status otomatis.
- Riwayat order dan detail order.
- Dashboard admin/kasir.
- Laporan sederhana: omzet, order, pembayaran, layanan terlaris, kasir aktif.
- Pengaturan toko.
- Audit log.
- Backup service export JSON sederhana.

## Fitur yang Belum Selesai

- Export PDF/printing native belum diaktifkan; saat ini invoice berupa preview rapi.
- Filter laporan custom tanggal masih tersedia di service/repository, belum dibuat kontrol UI detail.
- Backup/export sudah berupa service JSON, belum ada tombol unduh file di UI.
- Session login belum dipersist setelah aplikasi ditutup.

## Catatan Bug

- Flutter web tidak menjadi target utama karena SQLite lokal via `sqflite` tidak berjalan langsung di browser.
- Jika file Jakarta Sans belum ditambahkan ke `assets/fonts`, Flutter akan fallback ke font platform.

## Cara Menjalankan Project

```bash
flutter pub get
flutter run
```

Untuk validasi:

```bash
flutter analyze
flutter test
```

## Rencana Pengembangan Selanjutnya

- Tambahkan PDF/printing dengan package `pdf` dan `printing`.
- Tambahkan filter tanggal lengkap di UI laporan.
- Tambahkan export/import database dari UI admin.
- Tambahkan persistent session dan PIN kasir.
- Tambahkan stok/packing checklist per item laundry.
