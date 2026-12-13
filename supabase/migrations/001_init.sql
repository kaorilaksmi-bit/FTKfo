-- 001_init.sql: Skema database awal FTKfo (tabel, RLS, RPC, dan seed 5 ormawa)

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Tabel ormawa (5 ormawa tetap FTK Undiksha, 1 akun per ormawa)
CREATE TABLE public.ormawa (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nama text NOT NULL UNIQUE,
  deskripsi text NOT NULL DEFAULT '',
  logo_url text,
  kontak jsonb NOT NULL DEFAULT '{}'::jsonb,
  owner_id uuid UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 2. Tabel rahasia kode verifikasi (tidak pernah bisa dibaca aplikasi)
CREATE TABLE public.ormawa_secrets (
  ormawa_id uuid PRIMARY KEY REFERENCES public.ormawa(id) ON DELETE CASCADE,
  kode_verifikasi text NOT NULL
);

-- 3. Tabel agenda kegiatan (satu hari WITA, koordinat opsional)
CREATE TABLE public.agenda (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ormawa_id uuid NOT NULL REFERENCES public.ormawa(id) ON DELETE CASCADE,
  judul text NOT NULL,
  deskripsi text NOT NULL DEFAULT '',
  mulai timestamptz NOT NULL,
  selesai timestamptz NOT NULL,
  lokasi text NOT NULL,
  lat double precision,
  lng double precision,
  poster_url text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT agenda_waktu_valid CHECK (selesai >= mulai),
  CONSTRAINT agenda_satu_hari_wita CHECK (
    (mulai AT TIME ZONE 'Asia/Makassar')::date =
    (selesai AT TIME ZONE 'Asia/Makassar')::date
  ),
  CONSTRAINT agenda_koordinat_pasangan CHECK (
    (lat IS NULL AND lng IS NULL) OR (lat IS NOT NULL AND lng IS NOT NULL)
  )
);

CREATE INDEX idx_agenda_ormawa_mulai ON public.agenda (ormawa_id, mulai);
CREATE INDEX idx_agenda_mulai ON public.agenda (mulai);

-- 4. Tabel tertarik per perangkat (kunci gabungan)
CREATE TABLE public.tertarik (
  agenda_id uuid NOT NULL REFERENCES public.agenda(id) ON DELETE CASCADE,
  device_id text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (agenda_id, device_id)
);

-- Trigger pembaruan otomatis updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_ormawa_updated_at
  BEFORE UPDATE ON public.ormawa
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE OR REPLACE FUNCTION public.prevent_ormawa_nama_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.nama IS DISTINCT FROM OLD.nama THEN
    RAISE EXCEPTION 'Nama ormawa tidak boleh diubah';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_ormawa_prevent_nama_change
  BEFORE UPDATE ON public.ormawa
  FOR EACH ROW EXECUTE FUNCTION public.prevent_ormawa_nama_change();

CREATE TRIGGER trg_agenda_updated_at
  BEFORE UPDATE ON public.agenda
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 5. Row Level Security (RLS)
ALTER TABLE public.ormawa ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ormawa_secrets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.agenda ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tertarik ENABLE ROW LEVEL SECURITY;

-- ormawa: baca publik, ubah hanya pemilik
CREATE POLICY "ormawa_select_public"
  ON public.ormawa FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "ormawa_update_owner"
  ON public.ormawa FOR UPDATE
  TO authenticated
  USING (owner_id = auth.uid())
  WITH CHECK (owner_id = auth.uid());

-- agenda: baca publik, tambah/ubah/hapus hanya pemilik ormawa terkait
CREATE POLICY "agenda_select_public"
  ON public.agenda FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "agenda_insert_owner"
  ON public.agenda FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id = agenda.ormawa_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "agenda_update_owner"
  ON public.agenda FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id = agenda.ormawa_id AND o.owner_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id = agenda.ormawa_id AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "agenda_delete_owner"
  ON public.agenda FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id = agenda.ormawa_id AND o.owner_id = auth.uid()
    )
  );

-- ormawa_secrets dan tertarik sengaja tidak diberi policy langsung;
-- akses hanya melalui fungsi SECURITY DEFINER di bawah.

-- 6. Fungsi RPC atomik untuk klaim akun ormawa
CREATE OR REPLACE FUNCTION public.klaim_ormawa(p_ormawa_id uuid, p_kode text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid uuid := auth.uid();
  v_owner uuid;
  v_kode_valid text;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Autentikasi diperlukan untuk mengklaim ormawa';
  END IF;

  IF EXISTS (SELECT 1 FROM public.ormawa WHERE owner_id = v_uid) THEN
    RAISE EXCEPTION 'Akun ini sudah terhubung ke ormawa lain';
  END IF;

  SELECT owner_id INTO v_owner
  FROM public.ormawa
  WHERE id = p_ormawa_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Ormawa tidak ditemukan';
  END IF;

  IF v_owner IS NOT NULL THEN
    RAISE EXCEPTION 'Ormawa ini sudah memiliki akun terdaftar';
  END IF;

  SELECT kode_verifikasi INTO v_kode_valid
  FROM public.ormawa_secrets
  WHERE ormawa_id = p_ormawa_id;

  IF v_kode_valid IS NULL OR v_kode_valid <> p_kode THEN
    RAISE EXCEPTION 'Kode verifikasi tidak valid';
  END IF;

  UPDATE public.ormawa
  SET owner_id = v_uid
  WHERE id = p_ormawa_id;
END;
$$;

REVOKE ALL ON FUNCTION public.klaim_ormawa(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.klaim_ormawa(uuid, text) TO authenticated;

-- 7. Fungsi RPC untuk toggle dan agregasi tertarik
CREATE OR REPLACE FUNCTION public.toggle_tertarik(p_agenda_id uuid, p_device_id text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_tertarik boolean;
  v_total bigint;
BEGIN
  IF p_device_id IS NULL OR length(trim(p_device_id)) = 0 THEN
    RAISE EXCEPTION 'device_id tidak valid';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.agenda WHERE id = p_agenda_id) THEN
    RAISE EXCEPTION 'Agenda tidak ditemukan';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.tertarik
    WHERE agenda_id = p_agenda_id AND device_id = p_device_id
  ) THEN
    DELETE FROM public.tertarik
    WHERE agenda_id = p_agenda_id AND device_id = p_device_id;
    v_tertarik := false;
  ELSE
    INSERT INTO public.tertarik (agenda_id, device_id)
    VALUES (p_agenda_id, p_device_id);
    v_tertarik := true;
  END IF;

  SELECT count(*) INTO v_total
  FROM public.tertarik
  WHERE agenda_id = p_agenda_id;

  RETURN jsonb_build_object('tertarik', v_tertarik, 'total', v_total);
END;
$$;

REVOKE ALL ON FUNCTION public.toggle_tertarik(uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.toggle_tertarik(uuid, text) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_tertarik_counts()
RETURNS TABLE (agenda_id uuid, total bigint)
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT t.agenda_id, count(*)::bigint AS total
  FROM public.tertarik t
  GROUP BY t.agenda_id;
$$;

REVOKE ALL ON FUNCTION public.get_tertarik_counts() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_tertarik_counts() TO anon, authenticated;

-- 8. Seed 5 ormawa FTK dan kode verifikasi placeholder (ganti di dashboard sebelum rilis)
INSERT INTO public.ormawa (id, nama, deskripsi, kontak) VALUES
  ('10000000-0000-4000-8000-000000000001', 'BEM FTK', 'Badan Eksekutif Mahasiswa Fakultas Teknik dan Kejuruan Undiksha.', '{}'::jsonb),
  ('10000000-0000-4000-8000-000000000002', 'HMJ TI', 'Himpunan Mahasiswa Jurusan Teknik Informatika FTK Undiksha.', '{}'::jsonb),
  ('10000000-0000-4000-8000-000000000003', 'HMJ TEK-IN', 'Himpunan Mahasiswa Jurusan Teknologi Industri FTK Undiksha.', '{}'::jsonb),
  ('10000000-0000-4000-8000-000000000004', 'Study Club', 'Kelompok belajar dan riset mahasiswa FTK Undiksha.', '{}'::jsonb),
  ('10000000-0000-4000-8000-000000000005', 'POKJA', 'Kelompok Kerja mahasiswa FTK Undiksha.', '{}'::jsonb);

INSERT INTO public.ormawa_secrets (ormawa_id, kode_verifikasi) VALUES
  ('10000000-0000-4000-8000-000000000001', 'GANTI-KODE-BEM-FTK'),
  ('10000000-0000-4000-8000-000000000002', 'GANTI-KODE-HMJ-TI'),
  ('10000000-0000-4000-8000-000000000003', 'GANTI-KODE-HMJ-TEKIN'),
  ('10000000-0000-4000-8000-000000000004', 'GANTI-KODE-STUDY-CLUB'),
  ('10000000-0000-4000-8000-000000000005', 'GANTI-KODE-POKJA');
