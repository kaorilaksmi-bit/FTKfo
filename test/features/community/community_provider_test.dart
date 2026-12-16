import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';
import 'package:ftkfo/features/community/presentation/community_provider.dart';

class _FakeCommunityRepository implements CommunityRepository {
  List<CommunityOrmawa> cached = const <CommunityOrmawa>[];
  List<CommunityOrmawa> remote = const <CommunityOrmawa>[];
  Object? remoteError;

  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async => cached;

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async {
    if (remoteError != null) throw remoteError!;
    return remote;
  }
}

void main() {
  group('CommunityProvider', () {
    test('loads cache first, then updates from remote', () async {
      final repo = _FakeCommunityRepository()
        ..cached = const [
          CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'Cache desc'),
        ]
        ..remote = const [
          CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'Remote desc'),
          CommunityOrmawa(id: '2', nama: 'HMJ TI', deskripsi: 'Himpunan TI'),
        ];
      final provider = CommunityProvider(repo);

      await provider.loadOrmawa();

      expect(provider.status, CommunityStatus.data);
      expect(provider.isFromCache, isFalse);
      expect(provider.ormawaList.length, 2);
      expect(provider.ormawaList.first.deskripsi, 'Remote desc');
    });

    test('keeps cached data and marks isFromCache when offline', () async {
      final repo = _FakeCommunityRepository()
        ..cached = const [
          CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'Cache desc'),
        ]
        ..remoteError = const CommunityFailure('Offline');
      final provider = CommunityProvider(repo);

      await provider.loadOrmawa();

      expect(provider.status, CommunityStatus.data);
      expect(provider.isFromCache, isTrue);
      expect(provider.ormawaList.length, 1);
    });

    test('sets status gagal when offline and cache is empty', () async {
      final repo = _FakeCommunityRepository()
        ..cached = const []
        ..remoteError = const CommunityFailure('Gagal memuat');
      final provider = CommunityProvider(repo);

      await provider.loadOrmawa();

      expect(provider.status, CommunityStatus.gagal);
      expect(provider.errorMessage, 'Gagal memuat');
    });

    test('filters ormawa by name case-insensitively', () async {
      final repo = _FakeCommunityRepository()
        ..remote = const [
          CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: ''),
          CommunityOrmawa(id: '2', nama: 'HMJ TI', deskripsi: ''),
          CommunityOrmawa(id: '3', nama: 'HMJ TEK-IN', deskripsi: ''),
        ];
      final provider = CommunityProvider(repo);
      await provider.loadOrmawa();

      provider.setSearchQuery('hmj');
      expect(provider.filteredOrmawa.map((e) => e.nama).toList(), [
        'HMJ TI',
        'HMJ TEK-IN',
      ]);
    });
  });
}
