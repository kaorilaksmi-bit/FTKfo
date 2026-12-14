# Handoff Tim — FTKfo

Catatan serah terima antar sesi dan antar anggota tim. Tambahkan entri baru di bagian paling atas setiap selesai mengerjakan satu task (lihat aturan DoD di [AGENTS.md](../AGENTS.md)).

---

## 2026-12-14 — T01 — Kerangka app, tema, routing, koneksi Supabase, dan layar Welcome
- **Siapa / Pelaksana:** Ni Komang Laksmi Kaori (`2415051033`) — Ketua
- **Task & Status:** `T01` (`selesai`, diuji di HP oleh pelaksana; branch `feat/T01-kerangka`)
- **Tanggal:** 2026-12-14
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Package `supabase_flutter`, `google_fonts`, dan `provider` di `pubspec.yaml`.
  - Kerangka folder `lib/core/` (`config`, `services`, `theme`, `routing`) dan `lib/features/{auth,agenda,ormawa,community,saved,location}/`.
  - Tema Material 3 biru-putih (`#1450C8`, `#0B2A6F`, `#EAF2FF`, `#FFFFFF`, `#0B1F4D`, `#4A5F87`) dengan font `Plus Jakarta Sans`, routing (`AppRoutes`, `AppRouter`), konfigurasi Supabase `--dart-define` (`AppConfig`, `SupabaseService`), layar `WelcomeScreen` (dua tombol menuju layar kosong sementara), unit/widget test, dan bagian `"Cara menjalankan"` di `README.md`.
  - Cara menjalankan: `flutter pub get` lalu `flutter run --dart-define-from-file=.env` (atau `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`).
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` (tabel `ormawa` berisi 5 ormawa, `ormawa_secrets`, `agenda`, `tertarik`, RLS, dan RPC `klaim_ormawa`, `toggle_tertarik`, `get_tertarik_counts`).
  - `supabase/migrations/002_storage.sql` (bucket `poster` dan `logo` beserta policy Storage).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AppConfig` (`lib/core/config/app_config.dart`) dan `SupabaseService` (`lib/core/services/supabase_service.dart`, gunakan `SupabaseService.client`).
  - `AppColors` (`lib/core/theme/app_colors.dart`) dan `AppTheme.light()` (`lib/core/theme/app_theme.dart`).
  - `AppRoutes` (`lib/core/routing/app_routes.dart`) dan `AppRouter` (`lib/core/routing/app_router.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T01-kerangka` ke `main`.
  - Seluruh task fitur lanjutan (`T02`–`T17`), `MultiProvider` root, serta pembundelan aset font lokal untuk mode offline penuh.
- **Berikutnya Siapa:**
  - `T02` (Login Ormawa) — Ni Komang Laksmi Kaori (`2415051033`).
  - `T05` (`AgendaRepository` & `AgendaProvider`) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T13` (Community & Detail Ormawa) dan `T16` (Settings & About Us) — Gabriel Pranata Sembiring (`2415051086`).

---

## [YYYY-MM-DD] — [ID Task: Txx] — [Judul Singkat Task]
- **Pelaksana:** `<Nama Lengkap> (<NIM>)`
- **Branch / PR:** `feat/Txx-nama`
- **Status Migrasi Supabase:** `-`
- **Ringkasan Hasil:**
  - `-`
- **Komponen yang Bisa Dipakai Rekan:**
  - `-`
- **Verifikasi (`flutter analyze`, `flutter test`, device/emulator):**
  - `-`
- **Belum Selesai / Belum Diuji:**
  - `-`
- **Catatan untuk Task Berikutnya:**
  - `-`
