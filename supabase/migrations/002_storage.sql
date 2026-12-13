-- 002_storage.sql: Bucket dan policy RLS Storage untuk poster agenda dan logo ormawa

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('poster', 'poster', true, 1048576, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('logo', 'logo', true, 1048576, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Baca publik untuk bucket poster dan logo
CREATE POLICY "storage_public_read_poster_logo"
  ON storage.objects FOR SELECT
  TO anon, authenticated
  USING (bucket_id IN ('poster', 'logo'));

-- Unggah, ubah, dan hapus hanya oleh pemilik ormawa pada folder <ormawa_id>/
CREATE POLICY "storage_owner_insert_poster_logo"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id IN ('poster', 'logo')
    AND EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id::text = (storage.foldername(name))[1]
        AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "storage_owner_update_poster_logo"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (
    bucket_id IN ('poster', 'logo')
    AND EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id::text = (storage.foldername(name))[1]
        AND o.owner_id = auth.uid()
    )
  )
  WITH CHECK (
    bucket_id IN ('poster', 'logo')
    AND EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id::text = (storage.foldername(name))[1]
        AND o.owner_id = auth.uid()
    )
  );

CREATE POLICY "storage_owner_delete_poster_logo"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id IN ('poster', 'logo')
    AND EXISTS (
      SELECT 1 FROM public.ormawa o
      WHERE o.id::text = (storage.foldername(name))[1]
        AND o.owner_id = auth.uid()
    )
  );
