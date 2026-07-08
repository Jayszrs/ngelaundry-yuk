# CHANGELOG

Tanggal: 2026-07-08

Perubahan:
- Membuat struktur aplikasi LaundryKasir Pro dengan pemisahan `core`, `backend`, dan `frontend`.
- Menambahkan dependency lokal: `sqflite`, `sqflite_common_ffi`, `provider`, `crypto`, `intl`, dan `path`.
- Menambahkan SQLite schema, seed data admin/kasir, kategori, layanan, dan setting toko.
- Menambahkan model, repository, dan service untuk auth, user, pelanggan, layanan, order, pembayaran, laporan, setting, audit log, invoice, dan backup.
- Mengimplementasikan login role admin/kasir, dashboard, CRUD pelanggan, CRUD kasir, CRUD layanan/kategori, order laundry, invoice preview, pembayaran, riwayat, laporan, setting, dan audit log.
- Mengganti counter app default Flutter dengan aplikasi kasir laundry modular.
- Memperbarui widget test menjadi smoke test sederhana.

File yang diubah:
- `pubspec.yaml`
- `analysis_options.yaml`
- `lib/main.dart`
- `lib/app.dart`
- `lib/core/**`
- `lib/backend/**`
- `lib/frontend/**`
- `test/widget_test.dart`
- `PROJECT_NOTES.md`
- `CHANGELOG.md`

Catatan:
- `flutter analyze` sudah bersih.
- Invoice print/PDF native belum ditambahkan agar project tetap ringan dan tidak error.
