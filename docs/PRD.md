# PRD — FTKfo (v1)

**Rilis:** 19 Des 2026 | **Stack:** Flutter, Provider, Supabase (Auth, DB, Storage), SQLite

## 1. Masalah & Tujuan Terukur

### Masalah
Info kegiatan 5 ormawa FTK tersebar di grup chat dan media sosial sehingga mudah terlewat; mahasiswa tidak punya satu kalender terpadu, sering lupa jadwal, dan kesulitan membuka info saat sinyal kampus buruk; ormawa belum memiliki satu kanal resmi pengumuman agenda.

### Tujuan Terukur (v1)
1. **100% ormawa FTK aktif:** Kelima ormawa terakomodasi dalam 1 kalender terpadu pada 19 Des 2026.
2. **100% akses offline data tersimpan:** Agenda ter-cache, poster, dan *Agenda Saya* tetap terbaca tanpa internet.
3. **100% jadwal pengingat tepat:** Tiap agenda aktif bertanda *Tertarik* memicu pengingat lokal (H-1 19.00 WITA & 1 jam sebelum acara) saat toggle aktif.
4. **0 akses lintas-ormawa:** 1 akun per ormawa dan isolasi penuh ubah/hapus agenda melalui RLS.

## 2. Pengguna

- **Mahasiswa FTK (Tamu tanpa login):** Hanya baca agenda/profil ormawa, cari/filter, tandai *Tertarik*, simpan *Agenda Saya*, dan terima pengingat lokal.
- **Ormawa FTK (Login, 1 akun/ormawa):** **BEM FTK**, **HMJ TI**, **HMJ TEK-IN**, **Study Club**, **POKJA**. Mengelola agenda dan profil ormawanya sendiri.

## 3. Scope Versi 1

### Masuk Scope v1 (16 Layar)
- **Tamu:** Welcome, Beranda (ikon gerigi ke Settings), Activity List (kalender & daftar WITA), Detail Agenda (poster, jam mulai–selesai WITA, deskripsi, peta OpenStreetMap via `flutter_map` + *Buka peta* eksternal jika koordinat ada), Cari dan Filter Agenda (judul, ormawa, dan filter tanggal cepat: `Semua`, `Minggu ini`, `Bulan ini`, `Pilih tanggal` tunggal), Community (5 ormawa), Detail Ormawa (deskripsi, kontak WA/IG/email, agenda aktif & `Selesai`), Agenda Saya (SQLite offline), Settings (toggle pengingat, info jadwal tetap, perbarui/hapus cache agenda umum terpisah dari Agenda Saya, masuk ormawa, Feedback `mailto:`), About Us.
- **Mekanisme Tamu:** *Tertarik* (+1/-1 Supabase saat online; nonaktif saat offline), pengingat lokal (H-1 19.00 WITA & 1 jam sebelum mulai; dilewati tanpa error bila waktunya sudah lewat), cache SQLite agenda & poster (agenda `Selesai` di-cache 30 hari lalu dihapus otomatis).
- **Ormawa:** Daftar Ormawa (kode verifikasi berbeda per ormawa via RPC atomik `klaim_ormawa`, tanpa konfirmasi email), Login/Logout, Dashboard Ormawa (kartu `Lanjutkan draft` di atas daftar jika ada draft), Form Agenda (judul, tanggal satu hari, jam mulai & selesai WITA, lokasi, deskripsi, poster kamera/galeri ≤ 1 MB, *Simpan draft* 1 draft lokal SQLite), Pilih Lokasi di Peta (opsional, OpenStreetMap), Profil Ormawa (dibuka dari ikon logo di header Dashboard; ubah deskripsi, logo ≤ 1 MB terkompres, kontak).

### TIDAK Masuk Scope v1
Login mahasiswa, chat, pembayaran/tiket, push notification server, persetujuan admin, fakultas selain FTK, berita (News), dark mode, acara multi-hari, kustomisasi jam pengingat oleh user, reset password via email, ganti pengurus, hapus akun, tambah ormawa baru di aplikasi, edit/publikasi agenda ormawa saat offline.

## 4. Non-Functional Requirements (NFR)

- **Keamanan:** `.env` di luar Git & hanya pakai publishable key; tabel kode verifikasi tidak terbaca klien; `ormawa.owner_id UNIQUE`; RLS batasi ubah/hapus hanya untuk pemilik.
- **Keandalan:** Cache SQLite agenda, poster, & *Agenda Saya* terbaca offline; agenda `Selesai` otomatis dibersihkan dari cache setelah 30 hari; gagal koneksi tampilkan pesan + coba lagi tanpa crash; sinkron ulang perbarui/batalkan pengingat lokal.
- **Kemudahan Pakai:** Akses tamu tanpa login lewat 4 tab navigasi + Settings; form agenda memvalidasi input wajib & ukuran poster ≤ 1 MB.
- **Performa:** Data SQLite tampil < 1 detik saat offline; poster dibatasi ≤ 1 MB agar cepat di jaringan kampus.
- **Privasi:** Tanpa data pribadi mahasiswa; daftar tersimpan di perangkat, server hanya menyimpan agregat angka *Tertarik* per perangkat.

## 5. User Stories & Acceptance Criteria

- **US01:** Sebagai mahasiswa FTK, saya ingin melihat agenda di Beranda dan kalender, agar tidak melewatkan kegiatan.
  - **US01-AC1:** *Given* ada agenda aktif & lewat jam selesai WITA, *When* membuka Beranda/kalender, *Then* agenda aktif tampil di Beranda & kalender, sedangkan yang lewat jam selesai hanya tampil di kalender berlabel `Selesai`.
  - **US01-AC2:** *Given* tanggal terpilih kosong, *When* mengetuk tanggal itu, *Then* tampil pesan kosong tanpa error.
  - **US01-AC3:** *Given* tanpa internet, *When* membuka Beranda/kalender, *Then* data & poster tampil dari cache SQLite (atau pesan gagal muat + coba lagi bila cache kosong).
- **US02:** Sebagai mahasiswa FTK, saya ingin mencari dan memfilter agenda, agar cepat menemukan acara relevan.
  - **US02-AC1:** *Given* daftar agenda ada, *When* mengisi kata kunci atau filter ormawa bersama filter tanggal (`Semua`, `Minggu ini`, `Bulan ini`, atau 1 tanggal tunggal), *Then* hanya agenda yang cocok tampil.
  - **US02-AC2:** *Given* hasil filter kosong, *When* pencarian selesai, *Then* tampil pesan kosong dan tombol reset filter.
- **US03:** Sebagai mahasiswa FTK, saya ingin melihat detail agenda dan peta lokasi, agar tahu info lengkap dan rute acara.
  - **US03-AC1:** *Given* koordinat ada, *When* membuka Detail Agenda & mengetuk `Buka peta`, *Then* preview `flutter_map` tampil dan peta eksternal terbuka.
  - **US03-AC2:** *Given* koordinat kosong, *When* membuka Detail Agenda, *Then* hanya teks lokasi tampil dan tombol `Buka peta` disembunyikan.
- **US04:** Sebagai mahasiswa FTK, saya ingin melihat daftar 5 ormawa dan detail kontaknya, agar dapat menghubungi panitia.
  - **US04-AC1:** *Given* 5 ormawa tersedia, *When* membuka Community & memilih ormawa, *Then* tampil logo, deskripsi, kontak (WA/IG/email), serta agenda aktif & `Selesai`.
  - **US04-AC2:** *Given* koneksi gagal dan cache kosong, *When* membuka Community, *Then* tampil pesan gagal memuat dan tombol muat ulang.
- **US05:** Sebagai mahasiswa FTK, saya ingin menandai *Tertarik* dan menyimpan ke *Agenda Saya* dengan pengingat, agar tidak lupa jadwal.
  - **US05-AC1:** *Given* online & agenda aktif, *When* menekan `Tertarik`, *Then* angka server `+1`, masuk *Agenda Saya* (SQLite), dan pengingat lokal dijadwalkan untuk waktu yang belum lewat saja (H-1 19.00 WITA & 1 jam sebelum acara; jika sudah lewat pukul 19.00 H-1 hanya 1 jam sebelum, jika < 1 jam lagi tidak ada pengingat & tanpa pesan error).
  - **US05-AC2:** *Given* online & sudah ditandai, *When* membatalkan `Tertarik`, *Then* angka `-1`, terhapus dari *Agenda Saya*, dan pengingat dibatalkan.
  - **US05-AC3:** *Given* tanpa internet/koneksi gagal, *When* membuka *Agenda Saya* atau Detail Agenda, *Then* *Agenda Saya* terbaca offline, sedangkan tombol `Tertarik` nonaktif dengan pesan butuh internet.
- **US06:** Sebagai mahasiswa FTK, saya ingin mengatur pengingat, cache, About Us, dan Feedback, agar aplikasi nyaman dipakai.
  - **US06-AC1:** *Given* di Settings, *When* menekan `Hapus cache agenda`, *Then* cache agenda umum terhapus tanpa menghapus *Agenda Saya* dan pengingatnya.
  - **US06-AC2:** *Given* mengetuk toggle pengingat atau `Feedback`, *When* dijalankan, *Then* pengingat lokal aktif/batal atau aplikasi email terbuka (`mailto:` ke `laksmi.kaori@student.undiksha.ac.id`, `pradhana@student.undiksha.ac.id`, `tina.ellina@student.undiksha.ac.id`, `gabriel.pranata@student.undiksha.ac.id`).
- **US07:** Sebagai pengurus ormawa, saya ingin mendaftar (klaim) dengan kode verifikasi dan login, agar hanya pengurus sah yang mengelola agenda.
  - **US07-AC1:** *Given* ormawa belum diklaim & kode valid, *When* mendaftar tanpa konfirmasi email, *Then* RPC `klaim_ormawa` mengikat `owner_id` atomik dan masuk Dashboard Ormawa.
  - **US07-AC2:** *Given* ormawa sudah terdaftar, kode salah, atau koneksi gagal, *When* daftar/login, *Then* akses ditolak dengan pesan error jelas.
- **US08:** Sebagai pengurus ormawa, saya ingin menambah, menyimpan draft lokal, mengubah, dan menghapus agenda sendiri, agar jadwal selalu akurat.
  - **US08-AC1:** *Given* login & online dengan form valid (satu hari, jam mulai & selesai WITA, poster ≤ 1 MB), *When* menekan `Simpan Agenda`, *Then* tersimpan ke Supabase, draft lokal (jika ada) otomatis terhapus, dan agenda tampil di Dashboard.
  - **US08-AC2:** *Given* menekan `Simpan draft` atau mengirim form tanpa internet, *When* dijalankan, *Then* 1 draft terakhir tersimpan di SQLite lokal sebagai kartu `Lanjutkan draft` di atas daftar Dashboard, sedangkan aksi server ditolak dengan pesan butuh internet.
  - **US08-AC3:** *Given* pengurus mengubah/menghapus agendanya (termasuk status `Selesai`), *When* mahasiswa sinkron berikutnya, *Then* *Agenda Saya* terbarui/terhapus dan pengingat dijadwalkan ulang/dibatalkan.
  - **US08-AC4:** *Given* ormawa A mencoba mengubah/menghapus agenda ormawa B (lewat aplikasi atau API), *When* diproses, *Then* RLS menolak dan data ormawa B tetap utuh.
- **US09:** Sebagai pengurus ormawa, saya ingin mengubah profil ormawa dan logout, agar info organisasi mutakhir.
  - **US09-AC1:** *Given* login & online dan membuka Profil Ormawa dari ikon logo di header Dashboard, *When* menyimpan deskripsi, logo (≤ 1 MB terkompres), atau kontak, *Then* data tampil di Detail Ormawa dan tombol kembali menuju Dashboard; saat offline/koneksi gagal, ditolak dengan pesan error.
  - **US09-AC2:** *Given* menekan logout di Dashboard, *When* dikonfirmasi, *Then* sesi Auth dihapus dan kembali ke layar tamu.
