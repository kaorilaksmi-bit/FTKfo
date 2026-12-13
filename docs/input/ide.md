# Ide Awal FTKfo

Dokumen ini adalah bahan awal proyek. Ditulis oleh Ketua dan disepakati seluruh anggota tim.

## 1. Siapa penggunanya?

- **Mahasiswa FTK (tamu).** Memakai aplikasi tanpa login. Hanya membaca agenda, menyimpan agenda yang diminati, dan menerima pengingat.
- **Ormawa FTK.** Ada 5 ormawa: BEM FTK, HMJ TI, HMJ TEK-IN, Study Club, dan POKJA. Setiap ormawa hanya punya 1 akun. Akun ini dipakai pengurus untuk mengelola agenda ormawanya.

## 2. Masalahnya apa?

- Informasi kegiatan ormawa FTK tersebar di banyak grup chat dan poster media sosial, sehingga mudah terlewat.
- Mahasiswa sulit melihat semua kegiatan FTK dalam satu kalender.
- Ormawa tidak punya satu tempat resmi untuk mengumumkan kegiatan.
- Mahasiswa sering lupa jadwal kegiatan yang sudah diminati.
- Informasi sulit dibuka saat sinyal buruk di area kampus.

## 3. Apa yang diharapkan bisa dilakukan?

**Mahasiswa (tanpa login)**
- Melihat agenda kegiatan FTK dalam bentuk kalender dan daftar.
- Mencari agenda berdasarkan judul, ormawa, atau tanggal.
- Melihat detail agenda: poster, deskripsi, jam, dan lokasi di peta.
- Menandai agenda dengan tombol Tertarik, dan melihatnya di Agenda Saya.
- Menerima notifikasi pengingat sebelum agenda dimulai.
- Melihat daftar 5 ormawa dan profilnya.
- Tetap bisa melihat agenda yang pernah dimuat saat tidak ada internet (offline).

**Ormawa (dengan login)**
- Mendaftar dengan memilih ormawa dan memasukkan kode verifikasi. Satu ormawa hanya bisa punya satu akun.
- Login dan logout.
- Menambah, mengedit, dan menghapus agenda milik ormawa sendiri.
- Mengunggah poster dari kamera atau galeri.
- Memilih lokasi kegiatan di peta.
- Mengubah profil ormawa: deskripsi, logo, dan kontak.

**Daftar 16 layar**
Welcome, Beranda, Activity List (kalender), Detail Agenda, Cari dan Filter Agenda, Community, Detail Ormawa, Agenda Saya, Settings, About Us, Login Ormawa, Daftar Ormawa, Dashboard Ormawa, Form Agenda, Pilih Lokasi di Peta, Profil Ormawa.

## 4. Batasan

- **Waktu:** dikumpulkan paling lambat 19 Desember 2026.
- **Teknologi:** Flutter, Provider, pola Screen-Provider-Repository. Backend Supabase (Auth, Database, Storage). Cache offline dengan SQLite. Kerja tim lewat GitHub.
- **Keamanan:** URL dan key Supabase disimpan di file `.env` yang tidak masuk repo. Aplikasi hanya memakai key publik (publishable), tidak pernah key rahasia.
- **Hal yang tidak dibuat di versi pertama:**
  - login mahasiswa
  - chat antar pengguna
  - pembayaran atau tiket kegiatan
  - fakultas selain FTK
  - berita (News)
  - mengelola ormawa baru dari dalam aplikasi (kelima ormawa sudah tetap)
  - ormawa mengedit agenda saat offline
- **Catatan jumlah "Tertarik":** dihitung per perangkat tanpa login, sehingga angkanya hanya perkiraan dan bisa bertambah jika data aplikasi dihapus.

## 5. Bahan lain

Letakkan di folder `docs/input/`: tangkapan layar desain FTKfo dan catatan diskusi tim.