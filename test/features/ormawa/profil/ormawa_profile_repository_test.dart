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

      expect(uploadedPath, matches(RegExp(r'^ormawa-1/logo_\d+\.png$')));
      expect(uploadedType, 'image/png');
      expect(url, contains('ormawa-1/logo_'));
    });

    test('uploadLogo menghasilkan path berbeda pada dua unggahan berturut-turut',
        () async {
      final uploadedPaths = <String>[];
      final repo = SupabaseOrmawaProfileRepository(
        uploadFn: (path, bytes, contentType) async {
          uploadedPaths.add(path);
          return 'https://contoh.supabase.co/storage/v1/object/public/logo/$path';
        },
      );

      final url1 = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(50),
        extension: 'jpg',
      );
      final url2 = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(50),
        extension: 'jpg',
      );

      expect(uploadedPaths, hasLength(2));
      expect(uploadedPaths[0], isNot(uploadedPaths[1]));
      expect(url1, isNot(url2));
    });

    test(
        'updateProfile setelah upload mengembalikan logo_url yang berbeda dari sebelumnya',
        () async {
      final repo = SupabaseOrmawaProfileRepository(
        uploadFn: (path, bytes, contentType) async =>
            'https://contoh.supabase.co/storage/v1/object/public/logo/$path',
        updateRowsFn: (ormawaId, payload) async => [
          {
            'id': ormawaId,
            'nama': 'HMJ TI',
            'deskripsi': payload['deskripsi'],
            'kontak': payload['kontak'],
            'logo_url': payload['logo_url'],
          },
        ],
      );

      final firstUrl = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(50),
        extension: 'jpg',
      );
      final firstProfile = await repo.updateProfile(
        ormawaId: 'ormawa-1',
        deskripsi: 'D1',
        kontak: '@hmjti',
        logoUrl: firstUrl,
      );

      final secondUrl = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(50),
        extension: 'jpg',
      );
      final secondProfile = await repo.updateProfile(
        ormawaId: 'ormawa-1',
        deskripsi: 'D1',
        kontak: '@hmjti',
        logoUrl: secondUrl,
      );

      expect(secondProfile.logoUrl, isNotNull);
      expect(secondProfile.logoUrl, isNot(firstProfile.logoUrl));
    });

    test(
        'deleteLogoByUrl mengabaikan error (best-effort) dan menolak hapus milik ormawa lain',
        () async {
      final deletedPaths = <String>[];
      final repo = SupabaseOrmawaProfileRepository(
        deleteLogoFn: (path) async {
          deletedPaths.add(path);
          throw Exception('storage error');
        },
      );

      await repo.deleteLogoByUrl(
        ormawaId: 'ormawa-1',
        logoUrl:
            'https://contoh.supabase.co/storage/v1/object/public/logo/ormawa-1/logo_1.jpg',
      );
      expect(deletedPaths, ['ormawa-1/logo_1.jpg']);

      await repo.deleteLogoByUrl(
        ormawaId: 'ormawa-1',
        logoUrl:
            'https://contoh.supabase.co/storage/v1/object/public/logo/ormawa-2/logo_1.jpg',
      );
      expect(deletedPaths, ['ormawa-1/logo_1.jpg']);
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
        retryDelay: Duration.zero,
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

    test('uploadLogo mengulang satu kali saat gagal jaringan sesaat lalu berhasil',
        () async {
      var attempts = 0;
      final repo = SupabaseOrmawaProfileRepository(
        retryDelay: Duration.zero,
        uploadFn: (path, bytes, contentType) async {
          attempts++;
          if (attempts == 1) {
            throw const SocketException('Koneksi basi');
          }
          return 'https://contoh.supabase.co/storage/v1/object/public/logo/$path';
        },
      );

      final url = await repo.uploadLogo(
        ormawaId: 'ormawa-1',
        bytes: Uint8List(50),
        extension: 'jpg',
      );

      expect(attempts, 2);
      expect(url, contains('ormawa-1/logo_'));
    });

    test(
        'updateProfile mengulang saat gagal jaringan sesaat, tetapi tidak mengulang untuk Akses ditolak',
        () async {
      var transientAttempts = 0;
      final retryRepo = SupabaseOrmawaProfileRepository(
        retryDelay: Duration.zero,
        updateRowsFn: (ormawaId, payload) async {
          transientAttempts++;
          if (transientAttempts == 1) {
            throw const SocketException('Reset');
          }
          return [
            {
              'id': ormawaId,
              'nama': 'HMJ TI',
              'deskripsi': payload['deskripsi'],
              'kontak': payload['kontak'],
              'logo_url': null,
            },
          ];
        },
      );

      final profile = await retryRepo.updateProfile(
        ormawaId: 'ormawa-1',
        deskripsi: 'D1',
        kontak: '@hmjti',
      );
      expect(transientAttempts, 2);
      expect(profile.deskripsi, 'D1');

      var rlsAttempts = 0;
      final rlsRepo = SupabaseOrmawaProfileRepository(
        retryDelay: Duration.zero,
        updateRowsFn: (_, _) async {
          rlsAttempts++;
          return [];
        },
      );

      await expectLater(
        () => rlsRepo.updateProfile(
          ormawaId: 'ormawa-1',
          deskripsi: 'D1',
          kontak: '@hmjti',
        ),
        throwsA(
          isA<OrmawaProfileFailure>().having(
            (e) => e.message,
            'message',
            'Akses ditolak',
          ),
        ),
      );
      expect(rlsAttempts, 1);
    });
  });
}
