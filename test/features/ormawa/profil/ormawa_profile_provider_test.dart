import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_provider.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_repository.dart';

class _FakeProfileRepository implements OrmawaProfileRepository {
  OrmawaProfile stored = const OrmawaProfile(
    id: 'ormawa-1',
    nama: 'HMJ TI',
    deskripsi: 'Deskripsi lama',
    kontak: '@hmjti',
    logoUrl:
        'https://contoh.supabase.co/storage/v1/object/public/logo/ormawa-1/logo_1.jpg',
  );
  bool uploadCalled = false;
  bool failLoadOnce = false;
  bool failUpdate = false;
  int _uploadSeq = 1;

  @override
  Future<OrmawaProfile> fetchMyProfile() async {
    if (failLoadOnce) {
      failLoadOnce = false;
      throw const OrmawaProfileFailure('Tidak ada koneksi internet.');
    }
    return stored;
  }

  @override
  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  }) async {
    uploadCalled = true;
    _uploadSeq++;
    return 'https://contoh.supabase.co/storage/v1/object/public/logo/$ormawaId/logo_$_uploadSeq.$extension';
  }

  @override
  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  }) async {
    if (failUpdate) {
      throw const OrmawaProfileFailure('Gagal menyimpan profil.');
    }
    stored = stored.copyWith(
      deskripsi: deskripsi,
      kontak: kontak,
      logoUrl: logoUrl,
    );
    return stored;
  }
}

void main() {
  group('OrmawaProfileProvider validation', () {
    test('validateDeskripsi maksimal 300 karakter', () {
      expect(
        OrmawaProfileProvider.validateDeskripsi('a' * 301),
        'Deskripsi maksimal 300 karakter.',
      );
      expect(OrmawaProfileProvider.validateDeskripsi('a' * 300), isNull);
    });

    test('validateKontak maksimal 100 karakter', () {
      expect(
        OrmawaProfileProvider.validateKontak('a' * 101),
        'Kontak maksimal 100 karakter.',
      );
      expect(OrmawaProfileProvider.validateKontak('@hmjti_undiksha'), isNull);
    });
  });

  group('OrmawaProfileProvider load and save', () {
    test('loadProfile dan saveProfile mengunggah logo jika ada', () async {
      final repo = _FakeProfileRepository();
      final provider = OrmawaProfileProvider(repo);

      await provider.loadProfile();
      expect(provider.profile?.nama, 'HMJ TI');

      provider.setPendingLogo(bytes: Uint8List(32), extension: 'jpg');
      final ok = await provider.saveProfile(
        deskripsi: 'Deskripsi baru',
        kontak: '@hmjti_baru',
      );

      expect(ok, isTrue);
      expect(repo.uploadCalled, isTrue);
      expect(provider.profile?.deskripsi, 'Deskripsi baru');
      expect(provider.profile?.kontak, '@hmjti_baru');
      expect(provider.pendingLogoBytes, isNull);
    });

    test('saveProfile tetap berhasil walau penghapusan logo lama gagal',
        () async {
      final repo = _FakeProfileRepository();
      final provider = OrmawaProfileProvider(
        repo,
        deleteOldLogoFn: ({required ormawaId, required logoUrl}) async {
          throw Exception('delete failed');
        },
      );

      await provider.loadProfile();
      final oldUrl = provider.profile?.logoUrl;

      provider.setPendingLogo(bytes: Uint8List(32), extension: 'jpg');
      final ok = await provider.saveProfile(
        deskripsi: 'Deskripsi baru',
        kontak: '@hmjti_baru',
      );

      expect(ok, isTrue);
      expect(provider.profile?.logoUrl, isNot(oldUrl));
      expect(provider.errorMessage, isNull);
    });

    test('loadProfile gagal lalu coba lagi berhasil', () async {
      final repo = _FakeProfileRepository()..failLoadOnce = true;
      final provider = OrmawaProfileProvider(repo);

      await provider.loadProfile();
      expect(provider.profile, isNull);
      expect(provider.errorMessage, 'Tidak ada koneksi internet.');

      await provider.loadProfile();
      expect(provider.profile?.nama, 'HMJ TI');
      expect(provider.errorMessage, isNull);
    });

    test('saveProfile saat profil null memuat profil dulu lalu menyimpan',
        () async {
      final repo = _FakeProfileRepository();
      final provider = OrmawaProfileProvider(repo);

      expect(provider.profile, isNull);
      final ok = await provider.saveProfile(
        deskripsi: 'Baru',
        kontak: '@baru',
      );

      expect(ok, isTrue);
      expect(provider.profile?.deskripsi, 'Baru');
    });

    test(
        'saveProfile membersihkan logo baru saat updateProfile gagal dan mempertahankan pendingLogoBytes',
        () async {
      final repo = _FakeProfileRepository()..failUpdate = true;
      final deletedUrls = <String>[];
      final provider = OrmawaProfileProvider(
        repo,
        deleteOldLogoFn: ({required ormawaId, required logoUrl}) async {
          deletedUrls.add(logoUrl);
        },
      );

      await provider.loadProfile();
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      provider.setPendingLogo(bytes: bytes, extension: 'jpg');

      final ok = await provider.saveProfile(
        deskripsi: 'Baru',
        kontak: '@baru',
      );

      expect(ok, isFalse);
      expect(provider.errorMessage, 'Gagal menyimpan profil.');
      expect(provider.pendingLogoBytes, bytes);
      expect(deletedUrls, hasLength(1));
      expect(deletedUrls.single, contains('logo_2.jpg'));
    });
  });
}
