# FTKfo

Aplikasi mobile agenda 5 ormawa FTK Undiksha (BEM FTK, HMJ TI, HMJ TEK-IN, Study Club, POKJA).

## Cara menjalankan

1. Pasang dependency Flutter:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi dengan memberikan nilai `SUPABASE_URL` dan `SUPABASE_ANON_KEY` lewat `--dart-define` (ganti dengan nilai proyek Supabase Anda):
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=contoh_anon_key_publik_palsu
   ```
   Atau simpan di file `.env` lokal (tidak masuk Git) lalu jalankan:
   ```bash
   flutter run --dart-define-from-file=.env
   ```
