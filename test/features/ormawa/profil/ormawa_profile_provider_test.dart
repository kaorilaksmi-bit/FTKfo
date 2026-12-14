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
  );
  bool uploadCalled = false;

  @override
  Future<OrmawaProfile> fetchMyProfile() async => stored;

  @override
  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  }) async {
    uploadCalled = true;
    return 'https://contoh.supabase.co/logo/$ormawaId/logo.$extension';
  }

  @override
  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  }) async {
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
  });
}
