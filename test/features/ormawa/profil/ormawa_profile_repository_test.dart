import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_repository.dart';

void main() {
  group('SupabaseOrmawaProfileRepository', () {
    test('fetchMyProfile memetakan data ormawa dan kontak jsonb', () async {
      final repo = SupabaseOrmawaProfileRepository(
        currentUidFn: () => 'uid-1',
        fetchRowFn: (uid) async => {
          'id': 'ormawa-1',
          'nama': 'HMJ TI',
          'deskripsi': 'Himpunan TI',
          'kontak': {'kontak': '@hmjti_undiksha'},
          'logo_url': 'https://contoh.supabase.co/logo.jpg',
        },
      );

      final profile = await repo.fetchMyProfile();
      expect(profile.id, 'ormawa-1');
      expect(profile.nama, 'HMJ TI');
      expect(profile.deskripsi, 'Himpunan TI');
      expect(profile.kontak, '@hmjti_undiksha');
    });

    test('uploadLogo menolak format non-gambar dan ukuran > 1 MB', () async {
      final repo = SupabaseOrmawaProfileRepository();

      await expectLater(
        () => repo.uploadLogo(
          ormawaId: 'ormawa-1',
          bytes: Uint8List(10),
          extension: 'gif',
        ),
        throwsA(
          isA<OrmawaProfileFailure>().having(
            (e) => e.message,
            'message',
            'Format logo harus JPEG, PNG, atau WebP.',
          ),
        ),
      );

      await expectLater(
        () => repo.uploadLogo(
          ormawaId: 'ormawa-1',
          bytes: Uint8List(SupabaseOrmawaProfileRepository.maxLogoBytes + 1),
          extension: 'jpg',
        ),
        throwsA(
          isA<OrmawaProfileFailure>().having(
            (e) => e.message,
            'message',
            'Ukuran logo melebihi batas maksimal 1 MB.',
          ),
        ),
      );
    });

    test('uploadLogo mengunggah ke folder <ormawa_id>/ dan mengembalikan URL',
        () async {
      String? uploadedPath;
      String? uploadedType;
      final repo = SupabaseOrmawaProfileRepository(
        uploadFn: (path, bytes, contentType) async {
          uploadedPath = path;
          uploadedType = contentType;
          return 'https://contoh.supabase.co/storage/v1/object/public/logo/$path';
        },
      );

      final url = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(100),
        extension: 'png',
      );

      expect(uploadedPath, 'ormawa-1/logo.png');
      expect(uploadedType, 'image/png');
      expect(url, contains('ormawa-1/logo.png'));
    });

    test('updateProfile melempar "Akses ditolak" jika .select() kosong (RLS)',
        () async {
      final repo = SupabaseOrmawaProfileRepository(
        updateRowsFn: (_, _) async => [],
      );

      await expectLater(
        () => repo.updateProfile(
          ormawaId: 'ormawa-lain',
          deskripsi: 'Ubah',
          kontak: '@lain',
        ),
        throwsA(
          isA<OrmawaProfileFailure>().having(
            (e) => e.message,
            'message',
            'Akses ditolak',
          ),
        ),
      );
    });

    test('updateProfile memetakan SocketException ke pesan offline', () async {
      final repo = SupabaseOrmawaProfileRepository(
        updateRowsFn: (_, _) async {
          throw const SocketException('No internet');
        },
      );

      await expectLater(
        () => repo.updateProfile(
          ormawaId: 'ormawa-1',
          deskripsi: 'Ubah',
          kontak: '@hmjti',
        ),
        throwsA(
          isA<OrmawaProfileFailure>().having(
            (e) => e.message,
            'message',
            'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
          ),
        ),
      );
    });
  });
}
