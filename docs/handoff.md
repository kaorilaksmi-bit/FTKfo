# Handoff Tim — FTKfo

Catatan serah terima antar sesi dan antar anggota tim. Tambahkan entri baru di bagian paling atas setiap selesai mengerjakan satu task (lihat aturan DoD di [AGENTS.md](../AGENTS.md)).

---

## 2026-12-17 — T17 — README, APK Rilis & Smoke Test
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`) menggantikan Tina Ellina Wati (`2415051043`)
- **Task & Status:** `T17` (`review`; branch `feat/T17-rilis-readme`)
- **Tanggal:** 2026-12-17
- **Yang Sudah Jadi & Verifikasi:**
  - `README.md` lengkap dalam bahasa Indonesia (deskripsi FTKfo, 5 ormawa, 2 peran, fitur utama, teknologi, prasyarat, konfigurasi `.env` dengan placeholder, migrasi database, cara menjalankan/menguji/build APK rilis + catatan debug key, cara pasang dari GitHub Release, struktur folder, tautan `docs/`, batasan v1, dan 4 anggota tim).
  - Penambahan 1 baris `<uses-permission android:name="android.permission.INTERNET" />` pada `android/app/src/main/AndroidManifest.xml`.
  - `flutter analyze --no-pub`: 0 issue (`No issues found!`).
  - `flutter test --no-pub`: 128/128 test lulus (`All tests passed!`).
  - `flutter build apk --release --dart-define-from-file=.env`: berhasil (`build/app/outputs/flutter-apk/app-release.apk`, 62.7MB).
- **Hasil Smoke Test (HP Lain oleh Pelaksana):**
  - APK rilis terpasang dan diuji langsung di HP lain oleh pengguna (`T17` dinyatakan lulus smoke test oleh pelaksana).
- **Bug / Catatan:**
  - Tidak ada perubahan kode fitur maupun bug baru yang ditemukan selama build; APK rilis ditandatangani dengan debug key bawaan (khusus keperluan tugas).
- **Yang Belum Selesai:**
  - Merge PR `feat/T17-rilis-readme` ke `main`.
  - Pembuatan Git tag `v1.0.0` dan unggah `app-release.apk` ke GitHub Release.

---

## 2026-12-16 — T16 — Settings & About Us
- **Siapa / Pelaksana:** Tina Ellina Wati (`2415051043`)
- **Task & Status:** `T16` (`selesai`, sudah diuji; toggle pengingat tersambung ke `T15`; branch `feat/T16-settings-about`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `TeamFeedbackConfig` (`lib/core/config/team_feedback_config.dart`): konstanta 4 email tim (`US06-AC2`), `buildFeedbackMailtoUri()`, dan data 4 anggota tim (`AGENTS.md` bagian 9).
  - Routing `AppRoutes.settings` & `AppRoutes.aboutUs` (`lib/core/routing/`), query `mailto` di `AndroidManifest.xml`, serta ikon gerigi di `BerandaScreen` (`lib/features/agenda/presentation/beranda_screen.dart`).
  - `AgendaRepository.clearCache()` & `AgendaProvider.clearCache()`: menghapus hanya `cached_agenda` dan `agenda_posters/` tanpa menyentuh `saved_agenda`, `saved_posters/`, maupun pengingat `T15`.
  - `SettingsScreen` & `AboutUsScreen` (`lib/features/saved/presentation/`): toggle `"Pengingat agenda"` tersambung ke `ReminderProvider.setReminderEnabled` (`T15`), info jadwal WITA, `"Perbarui cache agenda"`, `"Hapus cache agenda"` dengan konfirmasi, `"Masuk sebagai Ormawa"`, `"Feedback"` (`mailto:`), dan `"About Us"` (4 nama lengkap & NIM).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Mulai Jelajahi"** -> ketuk ikon gerigi di pojok kanan atas **Beranda**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T16`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `SettingsScreen`, `AboutUsScreen` (`lib/features/saved/presentation/`), `TeamFeedbackConfig` (`lib/core/config/team_feedback_config.dart`), `AppRoutes.settings`, `AppRoutes.aboutUs`, dan `AgendaProvider.clearCache()`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T16-settings-about` ke `main`.
  - Task `T17` (`README.md`, build APK rilis `--dart-define-from-file=.env`, Git tag, GitHub Release, dan smoke test menyeluruh).
- **Berikutnya Siapa:**
  - `T17` — Tina Ellina Wati (`2415051043`) / Ketua tim.

---

## 2026-12-16 — T15 — Notifikasi Pengingat Lokal WITA
- **Siapa / Pelaksana:** Tina Ellina Wati (`2415051043`)
- **Task & Status:** `T15` (`selesai`, sudah diuji; branch `feat/T15-notifikasi`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `flutter_local_notifications: ^18.0.1` dan `timezone: ^0.10.0` di `pubspec.yaml`, `coreLibraryDesugaring` di `android/app/build.gradle.kts`, serta `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, dan receiver notifikasi di `AndroidManifest.xml` (tanpa izin exact alarm).
  - `WitaReminderHelper` (`lib/core/services/wita_reminder_helper.dart`) & `LocalNotificationService` / `FlutterLocalNotificationService` (`lib/core/services/local_notification_service.dart`): hitung jadwal `H-1 19.00 WITA` dan `1 jam sebelum mulai` (`Asia/Makassar`), lewati waktu lewat tanpa error, ID notifikasi deterministik per `(agendaId, jenis)`, dan mode `inexactAllowWhileIdle`.
  - `ReminderRepository` / `LocalReminderRepository` (`lib/features/saved/data/reminder_repository.dart`) & `ReminderProvider` (`lib/features/saved/presentation/reminder_provider.dart`): simpan toggle `reminder_enabled` di `app_prefs`, jadwalkan/batalkan saat `Tertarik` berubah, `setReminderEnabled(bool)` untuk layar `Settings` (`T16`), serta `syncReminders` (jadwal ulang jika berubah, batal jika terhapus, tidak menghapus saat gagal/offline).
  - Terhubung ke `SavedProvider.onToggleHook` & `onSyncHook` di `lib/main.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, setujui izin notifikasi, lalu tekan **Tertarik** pada **Detail Agenda** yang masih aktif.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T15`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `ReminderProvider` (`lib/features/saved/presentation/reminder_provider.dart`): gunakan `isEnabled` dan `setReminderEnabled(bool)` pada layar **Settings** (`T16`).
  - `WitaReminderHelper` & `LocalNotificationService` (`lib/core/services/`), serta `ReminderRepository` / `LocalReminderRepository` (`lib/features/saved/data/reminder_repository.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T15-notifikasi` ke `main`.
  - Task `T16` (`Settings` & `About Us`) dan `T17` (`README.md`, build APK rilis, tag, smoke test).
- **Berikutnya Siapa:**
  - `T16`–`T17` — Tina Ellina Wati (`2415051043`).

---

## 2026-12-16 — T14 — Tertarik & Agenda Saya
- **Siapa / Pelaksana:** Tina Ellina Wati (`2415051043`)
- **Task & Status:** `T14` (`selesai`, sudah diuji; branch `feat/T14-tertarik`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `SqliteSavedLocalStore` (`ftkfo_saved.db`: tabel `app_prefs` untuk `device_id` acak sekali per HP & `saved_agenda` terpisah dari `cached_agenda`) serta `LocalSavedPosterStorage` di folder `saved_posters/` (`lib/features/saved/data/saved_local_store.dart`).
  - `SupabaseSavedRepository` (`lib/features/saved/data/saved_repository.dart`): memanggil RPC `toggle_tertarik(p_agenda_id, p_device_id)`, `get_tertarik_counts()`, serta sinkronisasi `agenda` publik saat online (hanya menghapus jika kueri server sukses & agenda memang sudah terhapus; tidak menyentuh tabel `tertarik`).
  - `SavedProvider` (`lib/features/saved/presentation/saved_provider.dart`): manajemen hitungan `Tertarik` (default `0`), pencegahan ketukan ganda (`isToggling`), validasi offline & agenda `Selesai`, serta hook sinkron/toggle untuk `T15`.
  - `AgendaSayaScreen` (`lib/features/saved/presentation/agenda_saya_screen.dart`), pengisian dua `TODO(T14)` di `DetailAgendaScreen` (dengan fallback `SavedProvider`/`initialAgenda`), penyambungan tab `Tersimpan` di `AgendaGuestShellScreen`, dan pendaftaran `SavedProvider` di `lib/main.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Mulai Jelajahi"** -> buka **Detail Agenda** untuk menekan **Tertarik** -> lihat hasilnya di tab **Tersimpan** (`Agenda Saya`).
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T14`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `SavedProvider` (`lib/features/saved/presentation/saved_provider.dart`): gunakan `SavedProvider.onSyncHook` (`SavedSyncResult`: `savedAgendas`, `updatedAgendas`, `removedAgendaIds`) dan `SavedProvider.onToggleHook` (`Agenda`, `tertarik`) sebagai titik sambung penjadwalan/pembatalan pengingat pada `T15`.
  - `SavedRepository`, `SupabaseSavedRepository`, `SavedSyncResult`, `ToggleTertarikResult` (`lib/features/saved/data/saved_repository.dart`), `SavedLocalStore`, `SqliteSavedLocalStore` (`lib/features/saved/data/saved_local_store.dart`), dan `AgendaSayaScreen` (`lib/features/saved/presentation/agenda_saya_screen.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T14-tertarik` ke `main`.
  - Task `T15` (notifikasi pengingat lokal WITA & label pengingat di `Agenda Saya`), `T16` (`Settings` & `About Us`), dan `T17` (rilis APK & smoke test).
- **Berikutnya Siapa:**
  - `T15`–`T17` — Tina Ellina Wati (`2415051043`).

---

## 2026-12-16 — T13 — Community & Detail Ormawa
- **Siapa / Pelaksana:** Tina Ellina Wati (`2415051043`)
- **Task & Status:** `T13` (`selesai`, sudah diuji; branch `feat/T13-community`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `CommunityOrmawa` & `OrmawaContactItem` (`lib/features/community/data/community_ormawa.dart`): membaca profil publik ormawa serta format `kontak` `{"kontak": "..."}`, kunci `wa`/`ig`/`email`, maupun `{}`.
  - `CommunityRepository` / `SupabaseCommunityRepository` & `SqliteCommunityLocalCache` (`lib/features/community/data/community_repository.dart`): query kolom publik `id, nama, deskripsi, logo_url, kontak, updated_at` (tanpa `owner_id` / `ormawa_secrets`), cache lokal `cached_ormawa` (tampil cache dulu, lalu perbarui dari Supabase).
  - `CommunityProvider` (`lib/features/community/presentation/community_provider.dart`): state `loading`/`data`/`gagal`, flag `isFromCache`, dan filter pencarian nama ormawa (case-insensitive).
  - `CommunityScreen` & `DetailOrmawaScreen` (`lib/features/community/presentation/`): header biru melengkung, kolom `"Cari ormawa"`, 5 kartu ormawa (`OrmawaAvatar`, deskripsi singkat, jumlah agenda mendatang), error + tombol `"Muat ulang"` saat offline & cache kosong, kartu `Kontak`, dan daftar agenda aktif (ketuk ke `DetailAgendaScreen`) + `Selesai` (WITA via `AgendaProvider` & `AgendaWitaHelper`).
  - Terhubung ke tab `"Komunitas"` di `AgendaGuestShellScreen`, `"Semua"` & ketuk ormawa di `BerandaScreen`, `AppRoutes.detailOrmawa` di `app_router.dart`, serta `MultiProvider` di `lib/main.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Mulai Jelajahi"** -> buka tab **Komunitas** atau ketuk ormawa / **"Semua"** di **Beranda**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T13`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `CommunityOrmawa`, `OrmawaContactItem`, `CommunityRepository`, `SupabaseCommunityRepository` (`lib/features/community/data/`).
  - `CommunityProvider`, `CommunityScreen`, `DetailOrmawaScreen`, `DetailOrmawaArgs` (`lib/features/community/presentation/`), dan `AppRoutes.detailOrmawa` (`lib/core/routing/app_routes.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T13-community` ke `main`.
  - Task `T14`–`T17` (Tombol `Tertarik` & `Agenda Saya`, Notifikasi pengingat lokal WITA, `Settings` & `About Us`, Rilis APK).
- **Berikutnya Siapa:**
  - `T14`–`T17` — Tina Ellina Wati (`2415051043`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


>>>>>>> origin/main
## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T08 — Cari dan Filter Agenda (Anggota 2 T05–T08 Selesai)
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `T08` (`selesai`, sudah diuji; branch `feat/T08-cari-filter-agenda`) — **Seluruh task Anggota 2 (`T05`–`T08`) sudah selesai.**
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Pemakaian ulang kartu agenda `AgendaListCard` di `lib/features/agenda/presentation/agenda_shared_widgets.dart` (dipakai bersama oleh `ActivityListScreen` dan `CariAgendaScreen`).
  - Logika filter murni `AgendaFilter` (`lib/features/agenda/presentation/agenda_filter.dart`): logika **DAN** untuk kata kunci judul (case-insensitive), ormawa (`availableOrmawaOptions` dari data agenda + 5 ormawa FTK), dan tanggal WITA (`Semua`, `Minggu Ini` Senin–Minggu WITA, `Bulan Ini`, `Pilih Tanggal`), mengecualikan agenda `Selesai`, serta mengurutkan hasil dari waktu mulai terdekat.
  - `CariAgendaScreen` (`lib/features/agenda/presentation/cari_agenda_screen.dart`): header biru melengkung + search bar putih menumpuk di tepi bawah, dua kartu filter buka/tutup (`Ormawa` & `Tanggal`) dengan ringkasan pilihan saat tertutup, chip biru bercentang, tombol `"Pilih Tanggal"` dengan `showDatePicker`, ilustrasi keadaan kosong + tombol `"Reset Filter"`, banner offline, dan state error + `Coba Lagi`.
  - Terhubung dari ketukan search bar `"Cari agenda atau ormawa"` di `BerandaScreen` (`beranda_screen.dart`), dan ketukan kartu hasil menuju `DetailAgendaScreen`.
  - Unit & widget test di `test/features/agenda/agenda_filter_test.dart` dan `test/features/agenda/cari_agenda_screen_test.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Mulai Jelajahi"** -> ketuk search bar **"Cari agenda atau ormawa"** di **Beranda**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T08`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaFilter` dan `AgendaDateFilterType` (`lib/features/agenda/presentation/agenda_filter.dart`).
  - `CariAgendaScreen` (`lib/features/agenda/presentation/cari_agenda_screen.dart`) dan `AgendaListCard` (`lib/features/agenda/presentation/agenda_shared_widgets.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T08-cari-filter-agenda` ke `main`.
  - Placeholder bintang `Tertarik` nonaktif pada `AgendaListCard` (`agenda_shared_widgets.dart`) untuk `T14`, serta placeholder tab `Komunitas` (`T13`) & `Tersimpan` (`T14`).
  - Task `T09`–`T17` (modul ormawa, peta lokasi, community, saved/notifikasi, settings/about, rilis APK).
- **Berikutnya Siapa:**
  - `T09`–`T12` (Dashboard Ormawa, Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T07 — Detail Agenda (poster offline, WITA, preview peta OSM, dan Buka peta)
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `T07` (`selesai`, sudah diuji; branch `feat/T07-detail-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan package `flutter_map`, `latlong2`, dan `url_launcher` di `pubspec.yaml`, serta `<intent>` skema `geo` dan `https` pada `<queries>` di `android/app/src/main/AndroidManifest.xml` (atas persetujuan pengguna, tanpa `<uses-permission>` baru).
  - `DetailAgendaScreen` (`lib/features/agenda/presentation/detail_agenda_screen.dart`): membaca data agenda berdasarkan `agendaId` dari `AgendaProvider`, menampilkan poster cache lokal T05, chip ormawa, badge `Selesai`, tanggal lengkap & jam WITA (`formatDateFull`, `formatTimeRangeDot` di `agenda_wita_helper.dart`), deskripsi scrollable, serta bar bawah placeholder (`0 orang tertarik` + tombol `Tertarik` nonaktif).
  - Peta lokasi (`US03-AC1`, `US03-AC2`): preview `FlutterMap` hanya-baca (`userAgentPackageName: 'com.ftkfo.app'`) + marker + tombol `Buka peta` (`ExternalMapOpener`: URI `geo:` dengan fallback web OpenStreetMap dan `SnackBar` jika gagal) saat `lat` & `lng` tersedia; kotak `"Peta butuh internet"` saat offline; tersembunyi seluruhnya jika `lat` atau `lng` kosong.
  - Navigasi ketukan kartu agenda dari `BerandaScreen` dan `ActivityListScreen` ke `DetailAgendaScreen` (mempertahankan tanggal terpilih saat kembali).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, buka **Beranda** atau **Activity List**, lalu ketuk salah satu kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T07`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `DetailAgendaScreen` dan `ExternalMapOpener` (`lib/features/agenda/presentation/detail_agenda_screen.dart`).
  - `AgendaWitaHelper.formatDateFull()` dan `AgendaWitaHelper.formatTimeRangeDot()` (`lib/features/agenda/presentation/agenda_wita_helper.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T07-detail-agenda` ke `main`.
  - Placeholder tombol `Tertarik` dan teks `"0 orang tertarik"` di `DetailAgendaScreen` (`lib/features/agenda/presentation/detail_agenda_screen.dart`), `AgendaStarPlaceholderButton` (`agenda_shared_widgets.dart`), dan tab `Tersimpan` (`agenda_guest_shell_screen.dart`) untuk `T14`.
  - `T08` (`Cari dan Filter Agenda`) serta `T09`–`T17`.
- **Berikutnya Siapa:**
  - `T08` (Cari dan Filter Agenda) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T14` (Tombol `Tertarik` & `Agenda Saya`) — Gabriel Pranata Sembiring (`2415051086`): **sekarang sudah bisa dimulai** karena `T07` selesai; sambungkan tombol `Tertarik` dan jumlah tertarik di `_buildBottomPlaceholderBar` pada `lib/features/agenda/presentation/detail_agenda_screen.dart`, `AgendaStarPlaceholderButton` pada `lib/features/agenda/presentation/agenda_shared_widgets.dart`, serta tab `Tersimpan` pada `lib/features/agenda/presentation/agenda_guest_shell_screen.dart`.

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T06 — Beranda, Activity List, dan Shell 4 Tab Tamu
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `T06` (`selesai`, sudah diuji; branch `feat/T06-beranda-activity-list`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan package `table_calendar` di `pubspec.yaml` (atas persetujuan pengguna).
  - `AgendaWitaHelper` (`lib/features/agenda/presentation/agenda_wita_helper.dart`) dan komponen bersama (`agenda_shared_widgets.dart`: header biru melengkung, banner offline, state error + `Coba Lagi`, gambar poster lokal/URL, badge `Selesai`, ikon bintang placeholder nonaktif).
  - `BerandaScreen` (`beranda_screen.dart`): header `"Selamat datang di FTKfo"`, search bar `"Cari agenda atau ormawa"`, `"Agenda terdekat"` horizontal hanya untuk agenda aktif terurut terdekat, 5 ikon `"Ormawa FTK"` statis, dan kartu info `"Tekan Tertarik, dapat pengingat"`.
  - `ActivityListScreen` (`activity_list_screen.dart`): kalender bulanan WITA (`TableCalendar`) bertitik penanda agenda, daftar agenda tanggal terpilih (termasuk tanggal lampau dan badge `Selesai`), serta pesan kosong aman.
  - `AgendaGuestShellScreen` (`agenda_guest_shell_screen.dart`) terhubung dari `WelcomeScreen` -> **"Mulai Jelajahi"** (`AppRoutes.guestHome` di `app_router.dart`) dan `AgendaProvider` di `MultiProvider` `lib/main.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Mulai Jelajahi"** di `Welcome`, lalu jelajahi tab **Beranda** dan **Agenda** (`Activity List`).
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T06`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaGuestShellScreen` (`lib/features/agenda/presentation/agenda_guest_shell_screen.dart`).
  - `BerandaScreen`, `ActivityListScreen`, `AgendaWitaHelper`, dan widget di `agenda_shared_widgets.dart` (`lib/features/agenda/presentation/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T06-beranda-activity-list` ke `main`.
  - Placeholder/TODO navigasi: tap kartu agenda ke `Detail Agenda` (`T07`), tap search bar ke `Cari dan Filter Agenda` (`T08`), tap ormawa / `"Semua"` dan tab `Komunitas` (`T13`), serta tombol bintang `Tertarik` dan tab `Tersimpan` (`T14`).
  - Task `T07`–`T17`.
- **Berikutnya Siapa:**
  - `T07` & `T08` (Detail Agenda, Cari & Filter Agenda) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T09` (Dashboard Ormawa) — Tina Ellina Wati (`2415051043`).
  - `T13` (Community & Detail Ormawa) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-14 — T05 — AgendaRepository (Supabase + SQLite & poster lokal) & AgendaProvider
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `T05` (`selesai`, sudah diuji; branch `feat/T05-agenda-repository`)
- **Tanggal:** 2026-12-14
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan package `sqflite`, `path`, `path_provider`, dan `connectivity_plus` di `pubspec.yaml` (atas persetujuan pengguna).
  - Model `Agenda` (`lib/features/agenda/data/agenda.dart`) dengan konversi waktu WITA (`UTC+8`) serta pengecekan `isSelesaiAt` dan `isExpiredAt` (> 30 hari).
  - `AgendaRepository` / `SupabaseAgendaRepository` (`lib/features/agenda/data/agenda_repository.dart`): baca publik tabel `agenda` Supabase saat online, sinkron ke tabel SQLite `cached_agenda`, unduh & simpan poster lokal via `path_provider`, fallback baca `cached_agenda` saat offline, dan pembersihan otomatis agenda `Selesai` > 30 hari beserta file poster lokalnya.
  - `AgendaProvider` (`lib/features/agenda/presentation/agenda_provider.dart`) dengan status `loading`, `data` (terurut waktu mulai terdekat), `kosong`, dan `gagal` (beserta `retry()`).
  - Unit test di `test/features/agenda/agenda_repository_test.dart` dan `test/features/agenda/agenda_provider_test.dart`.
  - Cara menjalankan: `flutter test test/features/agenda/` atau integrasikan `AgendaProvider(SupabaseAgendaRepository()).loadAgendas()` di layar pada `T06`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T05`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `Agenda` (`lib/features/agenda/data/agenda.dart`).
  - `AgendaRepository`, `SupabaseAgendaRepository`, `AgendaFetchResult`, `AgendaFailure` (`lib/features/agenda/data/agenda_repository.dart`).
  - `AgendaProvider`, `AgendaStatus` (`lib/features/agenda/presentation/agenda_provider.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T05-agenda-repository` ke `main`.
  - Layar UI `Beranda`, `Activity List`, `Detail Agenda`, `Cari dan Filter Agenda` (`T06`–`T08`) serta task `T09`–`T17`.
- **Berikutnya Siapa:**
  - `T06`–`T08` (Beranda, Activity List, Detail, Cari & Filter Agenda) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T09` (Dashboard Ormawa) — Tina Ellina Wati (`2415051043`).
  - `T13` (Community & Detail Ormawa) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-14 — T04 — Profil Ormawa (deskripsi, logo, kontak)
- **Siapa / Pelaksana:** Ni Komang Laksmi Kaori (`2415051033`) — Ketua
- **Task & Status:** `T04` (`selesai`, sudah diuji; branch `feat/T04-profil`)
- **Tanggal:** 2026-12-14
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `image_picker` dan `flutter_image_compress` di `pubspec.yaml` (atas persetujuan pengguna).
  - `OrmawaProfile`, `OrmawaProfileRepository` (`fetchMyProfile`, `uploadLogo` ke bucket `logo` folder `<ormawa_id>/` ≤ 1 MB, `updateProfile` dengan `.select()` yang melempar `"Akses ditolak"` jika kosong), dan `OrmawaProfileProvider` (validasi deskripsi ≤ 300 karakter, kontak ≤ 100 karakter).
  - `ProfilOrmawaScreen` (logo bulat + bottom sheet Kamera/Galeri, nama & email read-only, deskripsi, kontak jsonb `{"kontak": "..."}`, simpan, keluar akun) terhubung dari ikon profil di Dashboard sementara dan `MultiProvider` di `main.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa, ketuk ikon profil di Dashboard sementara, ubah logo/deskripsi/kontak lalu tekan **"Simpan Perubahan"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T04`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaProfile`, `OrmawaProfileRepository`, `SupabaseOrmawaProfileRepository`, `OrmawaProfileFailure` (`lib/features/ormawa/profil/`).
  - `OrmawaProfileProvider` (`lib/features/ormawa/profil/ormawa_profile_provider.dart`) dan `AppRoutes.ormawaProfile` (`lib/core/routing/app_routes.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T04-profil` ke `main`.
  - Task `T05`–`T17` (agenda, dashboard penuh, community, saved, location, rilis).
- **Berikutnya Siapa:**
  - `T05` (`AgendaRepository` & `AgendaProvider`) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T13` (Community & Detail Ormawa) dan `T16` (Settings & About Us) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-14 — T03 — Daftar ormawa dan klaim akun
- **Siapa / Pelaksana:** Ni Komang Laksmi Kaori (`2415051033`) — Ketua
- **Task & Status:** `T03` (`selesai`, sudah diuji; branch `feat/T03-daftar`)
- **Tanggal:** 2026-12-14
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaOption`, `fetchAvailableOrmawa()` (hanya mengambil baris `ormawa` dengan `owner_id IS NULL`, tanpa membaca `ormawa_secrets`), dan `registerAndClaim()` (Opsi B: `signUp` -> fallback `signInWithPassword` jika email sudah terdaftar -> RPC `klaim_ormawa`, wajib `signOut()` setiap klaim gagal, pesan error bahasa Indonesia).
  - `AuthProvider` (`loadAvailableOrmawa`, `registerAndClaim`, validasi password min 8 karakter, konfirmasi password, dan kode verifikasi) serta `DaftarOrmawaScreen` sesuai desain `10 Daftar Ormawa.png` yang terhubung dari tombol **"Daftar"** di `LoginOrmawaScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk ke `Login Ormawa` -> **"Daftar"**, pilih ormawa yang belum terdaftar, masukkan kode verifikasi, email, password, dan konfirmasi password.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T03`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaOption`, `AuthRepository.fetchAvailableOrmawa()`, `AuthRepository.registerAndClaim()` (`lib/features/auth/data/auth_repository.dart`).
  - `AuthProvider.availableOrmawa`, `AuthProvider.loadAvailableOrmawa()`, `AuthProvider.registerAndClaim()` (`lib/features/auth/presentation/auth_provider.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T03-daftar` ke `main`.
  - Fitur `Profil Ormawa` (`T04`) dan task fitur lainnya (`T05`–`T17`).
- **Berikutnya Siapa:**
  - `T04` (Profil Ormawa) — Ni Komang Laksmi Kaori (`2415051033`).
  - `T05` (`AgendaRepository` & `AgendaProvider`) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T13` (Community & Detail Ormawa) dan `T16` (Settings & About Us) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-14 — T02 — Login ormawa, sesi tersimpan, dan keluar akun
- **Siapa / Pelaksana:** Ni Komang Laksmi Kaori (`2415051033`) — Ketua
- **Task & Status:** `T02` (`selesai`, sudah diuji; branch `feat/T02-login`)
- **Tanggal:** 2026-12-14
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AuthRepository` (`SupabaseAuthRepository`, `AuthFailure`) untuk `signIn`, `signOut`, `isSignedIn`, dan `currentUserEmail` dengan pesan error bahasa Indonesia (kredensial salah dan tanpa internet).
  - `AuthProvider` untuk validasi email/password dan state login/logout, serta `LoginOrmawaScreen` sesuai desain `09 Login Ormawa.png` yang terhubung dari `WelcomeScreen` menuju Dashboard sementara dan rute daftar sementara.
  - Root `ChangeNotifierProvider<AuthProvider>` di `main.dart` yang langsung membuka Dashboard sementara jika sesi masih tersimpan.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, tekan **"Masuk sebagai Ormawa"**, login dengan akun ormawa valid, tutup & buka ulang app untuk verifikasi sesi tersimpan, dan tekan **"Keluar"** untuk logout.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (sama seperti `T01`, tidak ada migrasi baru pada `T02`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AuthRepository`, `SupabaseAuthRepository`, `AuthFailure` (`lib/features/auth/data/auth_repository.dart`).
  - `AuthProvider` (`lib/features/auth/presentation/auth_provider.dart`) yang sudah tersedia via `Provider` di root aplikasi.
  - `AppRoutes.ormawaLogin`, `AppRoutes.ormawaDashboard`, `AppRoutes.ormawaRegister` (`lib/core/routing/app_routes.dart`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T02-login` ke `main`.
  - Fitur `Daftar Ormawa` (`T03`), `Profil Ormawa` (`T04`), dan `Dashboard Ormawa` penuh (`T09`).
- **Berikutnya Siapa:**
  - `T03` (Daftar Ormawa) — Ni Komang Laksmi Kaori (`2415051033`).
  - `T05` (`AgendaRepository` & `AgendaProvider`) — I Gede Pradhana Subawa Deningrat (`2415051030`).
  - `T13` (Community & Detail Ormawa) dan `T16` (Settings & About Us) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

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

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-15 — T10 — Form Agenda & Draft Lokal SQLite
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T10` (`selesai`, sudah diuji; branch `feat/T10-form-agenda`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `AgendaDraft` & `SqliteAgendaDraftStore` (`lib/features/ormawa/form/`): penyimpanan 1 draft lokal SQLite (`ftkfo_ormawa_draft.db`, tabel `agenda_draft`).
  - `OrmawaAgendaFormRepository` / `SupabaseOrmawaAgendaFormRepository` (`createAgenda` & `updateAgenda` dengan `.select()` dan `"Akses ditolak"` bila kosong) serta `OrmawaAgendaFormProvider` (validasi isian wajib & `selesai >= mulai`, konversi WITA ke UTC, `saveDraft`, dan `submit` yang menghapus draft saat sukses).
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`) sesuai desain `docs/input/12 Form Agenda.png`, serta kartu `"Lanjutkan draft"` dan navigasi dari `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, masuk sebagai ormawa -> tekan **"Tambah Agenda"** atau ketuk kartu agenda / **"Lanjutkan draft"**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T10`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `AgendaDraft`, `AgendaDraftStore`, `SqliteAgendaDraftStore`, `OrmawaAgendaFormRepository`, `OrmawaAgendaFormProvider`, `FormAgendaScreen` (`lib/features/ormawa/form/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T10-form-agenda` ke `main`.
  - Task `T11`–`T17`.
- **Berikutnya Siapa:**
  - `T11`–`T12` (Poster, Hapus Agenda, Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-15 — T09 — Dashboard Ormawa
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T09` (`selesai`, sudah diuji; branch `feat/T09-dashboard-ormawa`)
- **Tanggal:** 2026-12-15
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository` / `SupabaseOrmawaDashboardRepository`, dan `OrmawaDashboardProvider` (`lib/features/ormawa/dashboard/`) untuk mengambil data ormawa (`owner_id = auth.uid()`), daftar agenda terurut waktu mulai terdekat, dan jumlah `Tertarik` via RPC `get_tertarik_counts`.
  - `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`) sesuai desain `docs/input/11 Dashboard Ormawa.png`: header biru melengkung dengan avatar logo/inisial (ketuk ke `Profil Ormawa`), tombol `Keluar`, 3 kartu statistik (`Agenda aktif`, `Tertarik`, `Selesai`), daftar `"Agenda saya"` (kartu aktif & selesai), `RefreshIndicator`, state loading/kosong/error, serta tombol `"Tambah Agenda"` (placeholder `T10`).
  - Terhubung ke `AppRoutes.ormawaDashboard` di `lib/core/routing/app_router.dart`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login sebagai ormawa -> langsung masuk ke **Dashboard Ormawa**.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T09`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaItem`, `OrmawaDashboardRepository`, `OrmawaDashboardProvider`, `OrmawaDashboardScreen` (`lib/features/ormawa/dashboard/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T09-dashboard-ormawa` ke `main`.
  - Task `T10`–`T17`.
- **Berikutnya Siapa:**
  - `T10`–`T12` (Form Agenda, Poster, Pilih Lokasi) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T11 — Poster Agenda & Hapus Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T11` (`selesai`, sudah diuji; branch `feat/T11-poster-hapus-agenda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - `FormAgendaScreen` (`lib/features/ormawa/form/form_agenda_screen.dart`): bottom sheet Kamera/Galeri (`image_picker`), kompresi bertahap `flutter_image_compress` ≤ 1 MB, pratinjau poster, upload ke bucket `poster/<ormawa_id>/`, dan hapus poster lama saat diganti.
  - `OrmawaDashboardRepository.deleteAgenda` & `OrmawaDashboardProvider.deleteAgenda` (`lib/features/ormawa/dashboard/`): hapus baris `agenda` dulu dengan `.select()` (`"Akses ditolak"` bila kosong/RLS), lalu hapus file poster di Storage.
  - Dialog konfirmasi hapus agenda pada kartu di `OrmawaDashboardScreen`.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> buka `Tambah Agenda`/edit untuk unggah poster, atau tekan ikon hapus pada kartu agenda.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T11`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAgendaFormRepository.uploadPoster`, `OrmawaAgendaFormRepository.deletePosterByUrl`, `OrmawaDashboardRepository.deleteAgenda`.
- **Yang Belum Selesai:**
  - PR dan merge `feat/T11-poster-hapus-agenda` ke `main`.
  - Task `T12`–`T17`.
- **Berikutnya Siapa:**
  - `T12` (Pilih Lokasi di Peta) — Tina Ellina Wati (`2415051043`).
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---

## 2026-12-16 — T12 — Pilih Lokasi di Peta & Integrasi Form Agenda
- **Siapa / Pelaksana:** Gabriel Pranata Sembiring (`2415051086`)
- **Task & Status:** `T12` (`selesai`, sudah diuji; branch `feat/T12-pilih-lokasi-peta`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Penambahan `geolocator` (GPS) + izin `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION` di `AndroidManifest.xml`, serta `sqflite_common_ffi` di `lib/main.dart` untuk dukungan SQLite desktop.
  - `LocationPickerResult` & `PilihLokasiScreen` (`lib/features/location/`): peta `flutter_map` (`userAgentPackageName: 'com.ftkfo.app'`), tap peta untuk marker, tombol `"Gunakan lokasi saya"`, banner offline, `"Hapus Lokasi"`, dan `"Simpan Lokasi"`.
  - Integrasi koordinat `lat`/`lng` ke `FormAgendaScreen`, `OrmawaAgendaFormProvider`, dan `OrmawaAgendaFormRepository` (`lib/features/ormawa/form/`).
  - Perbaikan `OrmawaDashboardRepository` (`get_tertarik_counts()` tanpa parameter, kolom `total`) dan `SqliteAgendaDraftStore` (penanganan fallback desktop).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> `Tambah Agenda` -> ketuk ikon pin peta di sebelah `Lokasi`.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru pada `T12`).
- **Komponen yang Boleh Dipakai Rekan:**
  - `PilihLokasiScreen` & `LocationPickerResult` (`lib/features/location/`).
- **Yang Belum Selesai:**
  - PR dan merge `feat/T12-pilih-lokasi-peta` ke `main`.
  - Task `T13`–`T17`.
- **Berikutnya Siapa:**
  - `T13`–`T17` (Community, Tertarik & Agenda Saya, Notifikasi, Settings & About Us, Rilis) — Gabriel Pranata Sembiring (`2415051086`).

---


## 2026-12-16 — revisi T06: logo ormawa di Beranda
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `revisi T06: logo ormawa di Beranda` (`selesai`, sudah diuji; branch `fix/T06-logo-ormawa-beranda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - Model `OrmawaSummary` (`lib/features/agenda/data/ormawa_summary.dart`) dan `fetchOrmawaList()` pada `AgendaRepository` / `SupabaseAgendaRepository` untuk membaca `id, nama, logo_url, updated_at` dari tabel publik `ormawa` (tanpa membuat tabel cache `cached_ormawa` milik `T13`).
  - `AgendaProvider` memuat daftar ormawa di `loadAgendas()` (termasuk saat tarik-untuk-segarkan `RefreshIndicator`); bila gagal/offline tetap mempertahankan daftar agenda dan jatuh ke 5 ormawa baku tanpa logo (inisial).
  - Widget `OrmawaAvatar` (`lib/features/agenda/presentation/ormawa_avatar.dart`): menampilkan `Image.network` bulat dengan parameter versi `?v=<updated_at_ms>` (atau `&v=`) agar logo baru tidak tertahan cache, serta fallback lingkaran berwarna & inisial (`BEM`, `TI`, `TK`, `SC`, `PJ`, atau inisial otomatis) saat logo kosong, loading, atau gagal/offline.
  - `BerandaScreen` memakai `provider.ormawaList` + `OrmawaAvatar` (ketuk lingkaran & `"Semua"` tetap `TODO(T13)`).
  - Cara menjalankan: `flutter run --dart-define-from-file=.env` -> **"Mulai Jelajahi"** -> lihat baris **"Ormawa FTK"** di **Beranda**, tarik untuk refresh saat online untuk memuat logo terbaru, atau matikan internet untuk melihat fallback inisial.
- **Migrasi Supabase yang Sudah Dijalankan:**
  - `supabase/migrations/001_init.sql` dan `supabase/migrations/002_storage.sql` (tidak ada migrasi baru atau package baru).
- **Komponen yang Boleh Dipakai Rekan:**
  - `OrmawaAvatar` (`lib/features/agenda/presentation/ormawa_avatar.dart`) boleh dipakai oleh pemilik `T13` untuk layar **Community** dan **Detail Ormawa**.
  - `OrmawaSummary` (`lib/features/agenda/data/ormawa_summary.dart`) dan `AgendaProvider.ormawaList`.

---

## 2026-12-16 — perbaikan T04: Profil Ormawa
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `perbaikan T04: Profil Ormawa` (`selesai`, sudah diuji di device; branch `fix/T06-logo-ormawa-beranda`)
- **Tanggal:** 2026-12-16
- **Yang Sudah Jadi & Cara Menjalankannya:**
  - (a) `uploadLogo` di `ormawa_profile_repository.dart` kini mengunggah ke nama file unik `<ormawaId>/logo_<milidetik>.<ext>` dan `saveProfile` di `ormawa_profile_provider.dart` menghapus file logo lama di bucket `logo` secara best-effort, sehingga logo baru langsung tampil di **Profil Ormawa**, **Dashboard Ormawa**, dan **Beranda**; `OrmawaDashboardScreen` memanggil `loadDashboard(silent: true)` setelah kembali dari layar Profil.
  - (b) Saat `loadProfile()` gagal (offline), `ProfilOrmawaScreen` menampilkan kartu gagal dengan tombol `"Coba lagi"` serta menonaktifkan pemilihan logo dan tombol Simpan sampai profil termuat; `saveProfile()` mencoba `loadProfile()` dulu bila `_profile` masih `null`; `ormawa_profile_repository.dart` melakukan satu kali retry otomatis untuk kegagalan jaringan sesaat (`SocketException`/`TimeoutException`/`ClientException`, bukan `'Akses ditolak'`/validasi); kegagalan simpan tampil via `SnackBar` sekaligus kotak merah (dengan auto-scroll); file logo baru yang sudah terunggah dibersihkan best-effort bila `updateProfile` gagal sementara `pendingLogoBytes` tetap dipertahankan.
  - **Catatan lingkup:** Perubahan ini menyentuh `lib/features/ormawa/profil/` dan `lib/features/ormawa/dashboard/` (milik rekan, disetujui oleh pengguna) serta `test/features/ormawa/profil/`, tanpa migrasi Supabase maupun package baru.
  - Cara menjalankan: `flutter run --dart-define-from-file=.env`, login ormawa -> ubah logo di **Profil Ormawa** lalu cek **Profil**, **Dashboard**, dan **Beranda**; uji juga mematikan lalu menyalakan internet di layar Profil, pilih logo, lalu tekan **"Simpan Perubahan"**.

---

## 2026-12-16 — T14 poster batal Tertarik + T11 hapus agenda selesai
- **Siapa / Pelaksana:** I Gede Pradhana Subawa Deningrat (`2415051030`)
- **Task & Status:** `T14` & `T11` (`selesai`, sudah diuji; branch `fix/T14-poster-hilang-batal-tertarik`)
- **Tanggal:** 2026-12-16
- **Penyebab:**
  - Saat batal `Tertarik`, `toggleTertarik` memanggil `deletePoster` dengan `posterLocalPath` milik cache umum (`agenda_posters/`) sehingga file cache ikut terhapus, dan `AgendaPosterImage` tidak jatuh ke `posterUrl` ketika file lokal hilang; selain itu `downloadPoster` dan `savePosterForAgenda` memakai nama file tetap `<agendaId>.<ext>` sehingga poster baru tertahan `ImageCache` Flutter.
  - Pada Dashboard Ormawa, kartu agenda berstatus `Selesai` tidak memiliki tombol hapus.
- **Yang Berubah:**
  - `LocalSavedPosterStorage.deletePoster` (`lib/features/saved/data/saved_local_store.dart`): membatasi penghapusan hanya di dalam `saved_posters` dengan `package:path`, serta mengenali pola nama lama `<agendaId>` dan nama baru `<agendaId>_...`.
  - `LocalPosterStorage.downloadPoster` (`lib/features/agenda/data/agenda_repository.dart`) & `LocalSavedPosterStorage.savePosterForAgenda` (`saved_local_store.dart`): menyimpan file lokal sebagai `<agendaId>_<nama_file_URL>.<ext>` dan menghapus file lama milik `agendaId` hanya setelah file baru berhasil tersimpan.
  - `AgendaPosterImage` (`lib/features/agenda/presentation/agenda_shared_widgets.dart`): jatuh ke `Image.network(posterUrl)` bila file lokal tidak ada/gagal dimuat.
  - `_OrmawaAgendaCard` & `_confirmAndDelete` (`lib/features/ormawa/dashboard/ormawa_dashboard_screen.dart`): menambahkan tombol hapus pada kartu `Selesai` (tanpa tombol edit) dengan kalimat konfirmasi *"Agenda ini juga akan hilang dari Agenda Saya pengunjung."* serta penurunan hitungan `Selesai` lewat `provider.deleteAgenda` (agenda yang dihapus juga hilang dari **Agenda Saya** pengunjung saat sinkron berikutnya).
  - Unit & widget test di `test/features/saved/saved_repository_test.dart`, `test/features/agenda/agenda_poster_image_test.dart`, `test/features/agenda/agenda_repository_test.dart`, dan `test/features/ormawa/dashboard/ormawa_dashboard_screen_test.dart`.
- **Cara Mencoba:**
  - Buka **Detail Agenda**, tekan **Tertarik** lalu batalkan -> poster agenda tetap tampil di **Detail Agenda**, **Beranda**, dan **Activity List**.
  - Ganti poster agenda dari **Form Agenda** -> cek tampilan mahasiswa (**Beranda**/**Detail Agenda**/**Agenda Saya**) menampilkan poster baru.
  - Di **Dashboard Ormawa**, ketuk ikon hapus pada kartu agenda `Selesai`, cek dialog peringatan bahwa agenda juga akan hilang dari **Agenda Saya** pengunjung, konfirmasi hapus, dan pastikan kartu hilang serta hitungan `Selesai` berkurang satu.

---
