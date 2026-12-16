import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';

class _FakeRemoteDataSource implements CommunityRemoteDataSource {
  List<CommunityOrmawa> items = const <CommunityOrmawa>[];
  Object? error;

  @override
  Future<List<CommunityOrmawa>> fetchPublicOrmawa() async {
    if (error != null) throw error!;
    return items;
  }
}

class _InMemoryLocalCache implements CommunityLocalCache {
  List<CommunityOrmawa> stored = const <CommunityOrmawa>[];

  @override
  Future<List<CommunityOrmawa>> readAll() async => stored;

  @override
  Future<void> replaceAll(List<CommunityOrmawa> items) async {
    stored = List<CommunityOrmawa>.from(items);
  }
}

void main() {
  group('CommunityOrmawa', () {
    test('parses kontak {"kontak": "..."}, wa/ig/email, and empty {} safely', () {
      final t04Format = CommunityOrmawa.fromMap({
        'id': '1',
        'nama': 'HMJ TI',
        'deskripsi': 'Himpunan TI',
        'kontak': {'kontak': 'IG: @hmjti_undiksha'},
      });
      expect(t04Format.contactItems.length, 1);
      expect(t04Format.contactItems.first.label, 'Kontak');
      expect(t04Format.contactItems.first.value, 'IG: @hmjti_undiksha');

      final keyedFormat = CommunityOrmawa.fromMap({
        'id': '2',
        'nama': 'BEM FTK',
        'deskripsi': 'BEM Fakultas',
        'kontak': {
          'wa': '08123456789',
          'ig': '@bemftk',
          'email': 'bem@undiksha.ac.id',
        },
      });
      expect(keyedFormat.contactItems.map((e) => e.label).toList(), [
        'WhatsApp',
        'Instagram',
        'Email',
      ]);

      final emptyKontak = CommunityOrmawa.fromMap({
        'id': '3',
        'nama': 'POKJA',
        'deskripsi': 'Kelompok kerja',
        'kontak': <String, dynamic>{},
      });
      expect(emptyKontak.contactItems, isEmpty);
    });

    test('round-trips through cache map', () {
      final item = CommunityOrmawa(
        id: 'id-1',
        nama: 'Study Club',
        deskripsi: 'Belajar dan riset',
        logoUrl: 'https://example.com/logo.png',
        kontak: const {'kontak': '@sc_ftk'},
        updatedAt: DateTime.utc(2026, 12, 16, 10, 0),
      );

      final restored = CommunityOrmawa.fromCacheMap(item.toCacheMap());
      expect(restored.id, item.id);
      expect(restored.nama, item.nama);
      expect(restored.deskripsi, item.deskripsi);
      expect(restored.logoUrl, item.logoUrl);
      expect(restored.contactItems.first.value, '@sc_ftk');
      expect(restored.updatedAt, item.updatedAt);
    });
  });

  group('SupabaseCommunityRepository', () {
    test('fetchAndCacheOrmawa sorts by default order and updates cache', () async {
      final remote = _FakeRemoteDataSource()
        ..items = const [
          CommunityOrmawa(id: '5', nama: 'POKJA', deskripsi: 'Kelompok kerja'),
          CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'BEM Fakultas'),
          CommunityOrmawa(id: '2', nama: 'HMJ TI', deskripsi: 'HMJ TI'),
        ];
      final cache = _InMemoryLocalCache();
      final repo = SupabaseCommunityRepository(
        remoteDataSource: remote,
        localCache: cache,
      );

      final result = await repo.fetchAndCacheOrmawa();

      expect(result.map((e) => e.nama).toList(), ['BEM FTK', 'HMJ TI', 'POKJA']);
      expect(cache.stored.length, 3);
      expect((await repo.readCachedOrmawa()).first.nama, 'BEM FTK');
    });

    test('fetchAndCacheOrmawa throws CommunityFailure on SocketException', () async {
      final remote = _FakeRemoteDataSource()
        ..error = const SocketException('No internet');
      final cache = _InMemoryLocalCache();
      final repo = SupabaseCommunityRepository(
        remoteDataSource: remote,
        localCache: cache,
      );

      expect(
        repo.fetchAndCacheOrmawa,
        throwsA(isA<CommunityFailure>()),
      );
    });
  });
}
