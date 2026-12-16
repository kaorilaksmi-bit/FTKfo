# FTKfo

**FTKfo** adalah aplikasi mobile agenda kegiatan resmi untuk **5 ormawa FTK Undiksha** (**BEM FTK**, **HMJ TI**, **HMJ TEK-IN**, **Study Club**, dan **POKJA**).

Aplikasi ini melayani dua peran pengguna:
- **Mahasiswa FTK (Tamu tanpa login):** melihat agenda terpadu, kalender WITA, detail lokasi, profil ormawa, menyimpan *Agenda Saya* secara offline, serta menerima pengingat lokal.
- **Pengurus Ormawa (Login, 1 akun per ormawa):** mengelola profil ormawa serta menambah, menyimpan draft lokal, mengubah, dan menghapus agenda milik ormawanya sendiri.

## Fitur Utama

- **Beranda & Kalender WITA (`Activity List`):** daftar agenda aktif terdekat, tampilan logo 5 ormawa FTK, kalender bulanan WITA dengan penanda tanggal ber-agenda, label `Selesai` untuk acara yang sudah lewat jam selesai WITA, serta banner mode offline.
- **Detail Agenda & Peta:** poster offline dari cache lokal, waktu lengkap WITA, deskripsi, preview peta OpenStreetMap hanya-baca (`flutter_map`), dan tombol **Buka peta** ke aplikasi peta eksternal bila koordinat tersedia.
- **Cari & Filter Agenda:** pencarian judul (case-insensitive), filter ormawa, dan filter tanggal cepat (`Semua`, `Minggu Ini`, `Bulan Ini`, `Pilih Tanggal` tunggal WITA).
- **Community & Detail Ormawa:** daftar 5 ormawa beserta logo, deskripsi, kontak (WA/IG/email), serta daftar agenda aktif dan `Selesai` (dengan cache `cached_ormawa`).
- **Tertarik & Agenda Saya (Offline):** tandai *Tertarik* lewat RPC `toggle_tertarik` saat online dan simpan ke SQLite lokal `saved_agenda` agar tetap terbaca saat offline.
- **Notifikasi Pengingat Lokal WITA:** penjadwalan otomatis H-1 pukul 19.00 WITA dan 1 jam sebelum acara (dilewati tanpa error bila sudah lewat), serta sinkronisasi ulang saat online.
- **Settings & About Us:** toggle pengingat, info jadwal pengingat, hapus cache agenda umum (terpisah dari *Agenda Saya*), tombol masuk ormawa, Feedback `mailto:`, dan daftar anggota tim.
- **Modul Pengurus Ormawa:** daftar & klaim akun dengan kode verifikasi (RPC `klaim_ormawa`), login/logout, *Profil Ormawa* (deskripsi, kontak, upload logo ≤ 1 MB), *Dashboard Ormawa* (statistik & *Lanjutkan draft*), *Form Agenda* + 1 draft lokal SQLite, upload/hapus poster ≤ 1 MB, serta *Pilih Lokasi di Peta* (GPS / tap peta).

## Teknologi

- **Framework:** Flutter & Dart
- **State Management:** Provider (`Screen -> Provider -> Repository`)
- **Backend:** Supabase (Auth, PostgreSQL + RLS + RPC, Storage)
- **Penyimpanan Lokal:** SQLite (`sqflite`) & `path_provider`
- **Peta:** `flutter_map` & `latlong2` (OpenStreetMap tanpa API key)
- **Notifikasi:** `flutter_local_notifications` & `timezone` (`Asia/Makassar`)

## Prasyarat

- **Dart SDK:** `^3.13.2` (sesuai `environment.sdk` di `pubspec.yaml`)
- **Flutter SDK** yang kompatibel dengan Dart `3.13.2`
- **Android SDK** (untuk menjalankan di device/emulator Android dan build APK)

## Konfigurasi (`.env`)

1. Salin `.env.example` menjadi `.env`:
   ```bash
   cp .env.example .env
   ```
2. Isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` milik proyek Supabase Anda di dalam `.env`:
   ```env
   SUPABASE_URL=https://contoh-proyek.supabase.co
   SUPABASE_ANON_KEY=contoh_publishable_atau_anon_key_publik
   ```
3. File `.env` **tidak masuk Git** (`.gitignore`). **`service_role` key tidak pernah dipakai** di aplikasi klien.

## Database (Supabase)

Jalankan skrip migrasi berikut secara berurutan di SQL Editor Supabase:
1. `supabase/migrations/001_init.sql` — tabel (`ormawa`, `ormawa_secrets`, `agenda`, `tertarik`), RLS, RPC (`klaim_ormawa`, `toggle_tertarik`, `get_tertarik_counts`), dan seed 5 ormawa.
2. `supabase/migrations/002_storage.sql` — bucket `poster` dan `logo` beserta policy Storage.

## Cara Menjalankan

1. Pasang dependency Flutter:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi:
   ```bash
   flutter run --dart-define-from-file=.env
   ```

## Cara Menguji

```bash
flutter analyze
flutter test
```

## Cara Build APK Rilis

```bash
flutter build apk --release --dart-define-from-file=.env
```

Hasil build berada di:
`build/app/outputs/flutter-apk/app-release.apk`

> **Catatan:** APK rilis ini ditandatangani dengan **debug key** bawaan (`signingConfigs.debug` pada `android/app/build.gradle.kts`) — hanya untuk keperluan tugas/pengujian, bukan untuk distribusi Google Play Store.

## Cara Memasang APK dari GitHub Release

1. Unduh file `app-release.apk` dari halaman **Releases** pada repositori GitHub ini.
2. Buka file APK di perangkat Android, lalu izinkan pemasangan dari sumber tidak dikenal (*Install unknown apps*) bila diminta.
3. Setelah terpasang, buka aplikasi **FTKfo**.

## Struktur Folder Singkat

- `lib/core/` — konfigurasi `--dart-define`, inisialisasi Supabase & SQLite, tema biru-putih, routing, helper zona WITA (`Asia/Makassar`), notifikasi lokal.
- `lib/features/auth/` — layar `Welcome`, `Login Ormawa`, `Daftar Ormawa`.
- `lib/features/agenda/` — `Beranda`, `Activity List`, `Detail Agenda`, `Cari dan Filter Agenda`, cache agenda & poster lokal.
- `lib/features/community/` — `Community` (5 ormawa) & `Detail Ormawa`.
- `lib/features/saved/` — *Agenda Saya*, toggle *Tertarik*, pengingat lokal, `Settings`, `About Us`.
- `lib/features/ormawa/` — `Dashboard Ormawa`, `Form Agenda` (+ draft lokal), dan `Profil Ormawa`.
- `lib/features/location/` — `Pilih Lokasi di Peta` (`flutter_map` + GPS).

Dokumen acuan:
- [PRD](docs/PRD.md)
- [Arsitektur Teknis](docs/ARCHITECTURE.md)
- [Daftar Task](docs/TASKS.md)
- [Handoff Tim](docs/handoff.md)

## Batasan Versi 1 (v1)

Tidak termasuk di v1: login mahasiswa, chat, pembayaran/tiket, push notification server, persetujuan admin, fakultas selain FTK, berita (News), dark mode, acara multi-hari, kustomisasi jam pengingat oleh user, reset password via email, ganti pengurus, hapus akun, tambah ormawa baru di aplikasi, serta edit/publikasi agenda ormawa saat offline.

## Anggota Tim

- **Ni Komang Laksmi Kaori** (`2415051033`)
- **I Gede Pradhana Subawa Deningrat** (`2415051030`)
- **Tina Ellina Wati** (`2415051043`)
- **Gabriel Pranata Sembiring** (`2415051086`)
