# Arsitektur Teknis — FTKfo (v1)

Acuan: [PRD.md](PRD.md) dan [AGENTS.md](../AGENTS.md). Prinsip utama: **solusi paling sederhana** dengan pola wajib `Screen -> Provider -> Repository -> Supabase / SQLite`.

## 1. Struktur Folder & Komponen Aplikasi

| Layer / Folder | Tugas Utama | Story |
| :--- | :--- | :--- |
| `lib/core/` | Konfigurasi `--dart-define`, inisialisasi Supabase & SQLite, helper zona WITA (`Asia/Makassar`), notifikasi lokal, router, cek koneksi, konstanta email feedback. | US01–US09 |
| `lib/features/auth/` | Welcome, Login Ormawa, Daftar Ormawa (`klaim_ormawa`), Logout. | US07, US09 |
| `lib/features/agenda/` | Beranda, Activity List (kalender), Detail Agenda, Cari & Filter Agenda, cache agenda & poster. | US01–US03 |
| `lib/features/community/` | Daftar 5 ormawa (Community) & Detail Ormawa (deskripsi, kontak, agenda aktif/`Selesai`). | US04 |
| `lib/features/saved/` | *Agenda Saya* (SQLite), toggle *Tertarik* via RPC, pengingat lokal, Settings, About Us. | US05, US06 |
| `lib/features/ormawa/` | Dashboard Ormawa (`Lanjutkan draft`), Form Agenda + 1 draft lokal SQLite, upload poster, Profil Ormawa. | US08, US09 |
| `lib/features/location/` | Pilih Lokasi di Peta (`flutter_map`), preview peta di Detail Agenda, buka peta eksternal. | US03, US08 |

**Alur Data:** `Screen` (UI murni) memanggil `Provider` (`ChangeNotifier`), `Provider` memanggil `Repository`. Hanya `Repository` yang mengakses `SupabaseClient`, `Database` (`sqflite`), dan plugin OS.

## 2. Daftar 16 Layar & Alur Navigasi

- **Pembuka:** `Welcome` -> pilih *Mulai Jelajahi* (ke `Beranda` tamu) atau *Masuk sebagai Ormawa* (ke `Login Ormawa`).
- **Tamu (4 Tab Bawah):** `Beranda` (ikon gerigi -> `Settings`), `Activity List` (kalender WITA), `Community` (5 ormawa), `Agenda Saya` (offline SQLite).
- **Sub-layar Tamu:** `Cari dan Filter Agenda` (dari `Beranda`), `Detail Agenda` (dari semua daftar agenda), `Detail Ormawa` (dari `Beranda`/`Community`), `Settings` (toggle pengingat, kelola cache, `Login Ormawa`, `Feedback` `mailto:`, `About Us`).
- **Alur Ormawa:** `Login Ormawa` <-> `Daftar Ormawa` -> `Dashboard Ormawa` -> `Form Agenda` (bisa ke `Pilih Lokasi di Peta`) dan `Profil Ormawa` (dari ikon logo di header Dashboard; tombol kembali menuju Dashboard).

## 3. Rencana Database (Supabase PostgreSQL)

Konfirmasi email di Supabase Auth dimatikan. Semua timestamp memakai `timestamptz` (ditampilkan/divalidasi dalam WITA), koordinat memakai `double precision` (boleh `NULL`).

- `ormawa`: `id` (uuid PK), `nama` (text UNIQUE), `deskripsi` (text), `logo_url` (text), `kontak` (jsonb: `wa`, `ig`, `email`), `owner_id` (uuid UNIQUE -> `auth.users`), `updated_at` (timestamptz).
- `ormawa_secrets`: `ormawa_id` (uuid PK -> `ormawa`), `kode_verifikasi` (text). Terpisah dan terkunci agar tidak pernah terbaca aplikasi.
- `agenda`: `id` (uuid PK), `ormawa_id` (uuid -> `ormawa`), `judul` (text), `deskripsi` (text), `mulai` (timestamptz), `selesai` (timestamptz, `>= mulai` & satu hari WITA), `lokasi` (text), `lat` (double precision NULL), `lng` (double precision NULL), `poster_url` (text NULL), `updated_at` (timestamptz).
- `tertarik`: `agenda_id` (uuid -> `agenda`), `device_id` (text), `PRIMARY KEY (agenda_id, device_id)`.

## 4. Aturan Akses (RLS) & Fungsi Database

- **Baca publik (`anon`, `authenticated`):** `SELECT` diizinkan pada `ormawa` dan `agenda`.
- **Tulis pemilik:** `INSERT/UPDATE/DELETE` pada `agenda` dan `UPDATE` pada `ormawa` hanya jika `owner_id = auth.uid()`.
- **Tabel tertutup:** `ormawa_secrets` dan `tertarik` mengaktifkan RLS tanpa policy langsung (tidak bisa dibaca/diubah lewat API tabel).
- **RPC `klaim_ormawa(p_ormawa_id, p_kode)` (`SECURITY DEFINER`):** Mengunci baris `ormawa` (`FOR UPDATE`), memastikan `owner_id IS NULL`, akun belum mengklaim ormawa lain, dan `p_kode` cocok dengan `ormawa_secrets`, lalu mengisi `owner_id = auth.uid()`.
- **RPC `toggle_tertarik(p_agenda_id, p_device_id)` & `get_tertarik_counts()`:** Satu-satunya jalur tulis dan baca jumlah `tertarik` tanpa mengekspos `device_id`.

## 5. Storage (`supabase/migrations/002_storage.sql`)

- Dua bucket publik untuk baca: `poster` dan `logo` (batas ukuran file 1 MB, format JPEG/PNG/WebP).
- Kebijakan `storage.objects`: `SELECT` untuk publik; `INSERT/UPDATE/DELETE` hanya `authenticated` di folder `<ormawa_id>/...` milik `auth.uid()`.

## 6. Cache Lokal SQLite & Penyimpanan Perangkat

- `cached_ormawa`: salinan 5 profil ormawa (US04).
- `cached_agenda`: agenda hasil sinkronisasi + path file poster lokal (`path_provider`); agenda `Selesai` > 30 hari dibersihkan otomatis; terhapus saat *Hapus cache agenda* (US01–US03, US06).
- `saved_agenda`: daftar *Agenda Saya* (terpisah dari `cached_agenda`, tidak ikut terhapus oleh *Hapus cache agenda*) + jadwal pengingat lokal (H-1 19.00 WITA & 1 jam sebelum acara) yang disinkronkan ulang saat online (US05, US06).
- `agenda_draft`: maksimal 1 draft lokal ormawa di SQLite; dihapus saat agenda tersimpan ke Supabase (US08).
- `app_prefs`: `device_id` (UUID lokal), toggle pengingat, waktu sinkron terakhir (US05, US06).

## 7. Konfigurasi & Rilis

- **Konfigurasi:** `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca lewat `String.fromEnvironment` (`--dart-define` / `--dart-define-from-file=.env`), tidak pernah ditulis di kode sumber.
- **Rilis:** Build `flutter build apk --release --dart-define-from-file=.env`, lalu unggah APK ke **GitHub Release** pada tag versi (mis. `v1.0.0`).

## 8. Package yang Dibutuhkan

| Package | Alasan Pemakaian | Story |
| :--- | :--- | :--- |
| `provider` | State management pola `Screen - Provider - Repository`. | US01–US09 |
| `supabase_flutter` | Auth ormawa, query/RLS DB, RPC, upload Storage. | US01–US09 |
| `sqflite`, `path`, `path_provider` | Cache SQLite offline, *Agenda Saya*, draft lokal, file poster offline. | US01–US08 |
| `flutter_local_notifications`, `timezone` | Penjadwalan pengingat lokal zona WITA (`Asia/Makassar`). | US05, US06 |
| `flutter_map`, `latlong2` | Peta OpenStreetMap tanpa API key (detail & pilih lokasi). | US03, US08 |
| `image_picker`, `flutter_image_compress` | Ambil poster/logo dari kamera/galeri dan kompres ≤ 1 MB. | US08, US09 |
| `url_launcher` | Buka aplikasi peta eksternal dan `mailto:` Feedback. | US03, US06 |
| `connectivity_plus` | Deteksi offline untuk nonaktifkan *Tertarik* dan form tulis ormawa. | US01, US05, US08, US09 |
| `table_calendar` | Kalender bulanan pada Activity List. | US01 |
| `intl`, `uuid` | Format tanggal/jam WITA dan generator `device_id` lokal. | US01–US08 |
