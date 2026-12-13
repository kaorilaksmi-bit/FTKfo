# AGENTS.md — Aturan Kerja Agen AI untuk FTKfo

## 1. Konteks Proyek & Dokumen Acuan
**FTKfo** adalah aplikasi mobile agenda 5 ormawa FTK Undiksha (BEM FTK, HMJ TI, HMJ TEK-IN, Study Club, POKJA) untuk mahasiswa (tamu tanpa login) dan pengurus ormawa (login, 1 akun per ormawa).

Selalu rujuk dokumen berikut sebelum merancang atau mengubah kode:
- `docs/PRD.md` — kebutuhan produk, batasan v1, NFR, user stories, dan acceptance criteria.
- `docs/ARCHITECTURE.md` — struktur folder, skema database, alur data, dan desain teknis.
- `docs/TASKS.md` — daftar task, penanggung jawab, dan status pengerjaan.
- `docs/handoff.md` — status terbaru tim, progres antar sesi, dan catatan serah terima.

## 2. Cara Kerja
- Kerjakan **satu task per permintaan**.
- **Jangan mengubah file di luar lingkup task** yang diminta.
- **Rencanakan dulu** sebelum melakukan perubahan besar atau menyentuh banyak file.
- Pilih **solusi paling sederhana** yang memenuhi acceptance criteria (hindari over-engineering).
- **Jangan menambah package** baru ke `pubspec.yaml` tanpa persetujuan eksplisit dari pengguna.

## 3. Teknologi & Pola Arsitektur
- **Stack:** Flutter, Provider, Supabase (Auth, Database, Storage), SQLite (`sqflite`).
- **Pola wajib:** `Screen -> Provider -> Repository`.
- **Pemisahan lapisan:** `Screen` / widget UI **tidak boleh** memanggil Supabase atau SQLite secara langsung; seluruh akses data eksternal dan cache lokal harus melalui `Repository`.

## 4. Keamanan
- **Jangan menaruh key, token, atau password** di dalam kode sumber (simpan konfigurasi publik di `.env` yang tidak masuk Git).
- **`service_role` key tidak pernah dipakai** di aplikasi klien.
- Hak akses baca/tulis/ubah/hapus ditegakkan dengan **Row Level Security (RLS)** di Supabase.
- **Kode verifikasi ormawa tidak pernah dikirim ke atau dibaca oleh aplikasi** (validasi hanya dilakukan di sisi server lewat RPC database).

## 5. Aturan Kerja Tim
- Awali setiap sesi dengan menjalankan `git pull` dan membaca `docs/handoff.md`.
- Kerjakan **hanya folder fitur milik task yang ditugaskan**.
- **File bersama** (`pubspec.yaml`, konfigurasi routing, dan file migrasi database) hanya boleh diubah jika task secara eksplisit menyebutkannya.

## 6. Aturan Git
- Buat **satu branch per task** dengan format: `feat/Txx-nama` (mis. `feat/T01-setup-auth`).
- Satu task dapat terdiri atas satu commit atau lebih; **setiap pesan commit wajib menyebut ID task** (mis. `T01: tambah halaman login ormawa`).
- **Jangan push langsung ke branch `main`**; integrasikan perubahan melalui **Pull Request**.

## 7. Definition of Done (DoD)
Sebuah task dinyatakan selesai hanya jika seluruh poin berikut terpenuhi:
1. `flutter analyze` bersih (0 error dan 0 warning/issue).
2. `flutter test` lulus seluruhnya.
3. Aplikasi dijalankan langsung di device/emulator untuk memverifikasi fitur terkait.
4. `docs/TASKS.md` diperbarui sesuai status task.
5. `docs/handoff.md` diperbarui dengan ringkasan hasil dan konteks berikutnya.
6. Laporkan secara jujur **bagian mana yang belum diuji**.

## 8. Catatan AI (`docs/ai-log/<NIM>.md`)
Setiap selesai satu task, tambahkan entri baru ke `docs/ai-log/<NIM>.md` (sesuai NIM pelaksana task) dengan format ringkas:
- **Tanggal & ID Task**
- **Prompt asli**
- **Tindakan agen** (maksimal 4 baris)

**Larangan keras:** Jangan pernah menulis API key, token, atau password ke dalam file AI log.

## 9. Anggota Tim (Halaman About & AI Log)
Halaman **About Us** wajib menampilkan nama lengkap dan NIM seluruh anggota tim berikut:
- Ni Komang Laksmi Kaori (`2415051033`)
- I Gede Pradhana Subawa Deningrat (`2415051030`)
- Tina Ellina Wati (`2415051043`)
- Gabriel Pranata Sembiring (`2415051086`)
