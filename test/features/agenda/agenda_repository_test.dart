import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';

class _FakeRemoteDataSource extends AgendaRemoteDataSource {
  _FakeRemoteDataSource({this.agendas = const <Agenda>[], this.error});

  List<Agenda> agendas;
  Object? error;
  int callCount = 0;

  @override
  Future<List<Agenda>> fetchPublicAgendas() async {
    callCount++;
    if (error != null) throw error!;
    return agendas;
  }
}

class _InMemoryLocalCache implements AgendaLocalCache {
  _InMemoryLocalCache([List<Agenda>? initial])
      : _items = List<Agenda>.from(initial ?? const <Agenda>[]);

  final List<Agenda> _items;

  @override
  Future<List<Agenda>> readAll() async {
    final copy = List<Agenda>.from(_items)
      ..sort((a, b) => a.mulai.compareTo(b.mulai));
    return copy;
  }

  @override
  Future<void> replaceAll(List<Agenda> agendas) async {
    _items
      ..clear()
      ..addAll(agendas);
  }

  @override
  Future<void> deleteByIds(List<String> ids) async {
    _items.removeWhere((item) => ids.contains(item.id));
  }

  @override
  Future<void> clear() async {
    _items.clear();
  }
}

class _FakePosterStorage implements PosterStorage {
  final Set<String> existingPaths = <String>{};
  final List<String> downloadedUrls = <String>[];
  final List<String> deletedPaths = <String>[];

  @override
  Future<String?> downloadPoster({
    required String agendaId,
    required String posterUrl,
  }) async {
    downloadedUrls.add(posterUrl);
    final path = '/local/posters/$agendaId.jpg';
    existingPaths.add(path);
    return path;
  }

  @override
  Future<bool> exists(String path) async => existingPaths.contains(path);

  @override
  Future<void> deleteFile(String path) async {
    deletedPaths.add(path);
    existingPaths.remove(path);
  }

  @override
  Future<void> clearAll() async {
    existingPaths.clear();
  }
}

Agenda _makeAgenda({
  required String id,
  required DateTime mulai,
  required DateTime selesai,
  String? posterUrl,
  String? posterLocalPath,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    ormawaNama: 'HMJ TI',
    judul: 'Agenda $id',
    deskripsi: 'Deskripsi $id',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'Aula FTK',
    posterUrl: posterUrl,
    posterLocalPath: posterLocalPath,
    updatedAt: mulai,
  );
}

void main() {
  group('Agenda timezone & expiry', () {
    test('WITA offset is UTC+8 and expiry triggers strictly after 30 days', () {
      final mulai = DateTime.utc(2026, 11, 1, 1, 0); // 09:00 WITA
      final selesai = DateTime.utc(2026, 11, 1, 4, 0); // 12:00 WITA
      final agenda = _makeAgenda(id: 'a1', mulai: mulai, selesai: selesai);

      expect(agenda.mulaiWita.hour, 9);
      expect(agenda.selesaiWita.hour, 12);
      expect(agenda.isSelesaiAt(DateTime.utc(2026, 11, 1, 3, 59)), isFalse);
      expect(agenda.isSelesaiAt(DateTime.utc(2026, 11, 1, 4, 1)), isTrue);

      final exactly30Days = selesai.add(const Duration(days: 30));
      final over30Days = selesai.add(const Duration(days: 30, seconds: 1));
      expect(agenda.isExpiredAt(exactly30Days), isFalse);
      expect(agenda.isExpiredAt(over30Days), isTrue);
    });
  });

  group('SupabaseAgendaRepository', () {
    test('online sync saves to cache and downloads poster', () async {
      final now = DateTime.utc(2026, 12, 14, 10, 0);
      final remoteItem = _makeAgenda(
        id: 'a1',
        mulai: now.add(const Duration(days: 1)),
        selesai: now.add(const Duration(days: 1, hours: 2)),
        posterUrl: 'https://example.com/p1.jpg',
      );

      final remote = _FakeRemoteDataSource(agendas: [remoteItem]);
      final cache = _InMemoryLocalCache();
      final posterStorage = _FakePosterStorage();

      final repo = SupabaseAgendaRepository(
        remoteDataSource: remote,
        localCache: cache,
        posterStorage: posterStorage,
        isOnlineChecker: () async => true,
        nowProvider: () => now,
      );

      final result = await repo.fetchAgendas();

      expect(result.isFromCache, isFalse);
      expect(result.agendas, hasLength(1));
      expect(result.agendas.first.posterLocalPath, '/local/posters/a1.jpg');
      expect(posterStorage.downloadedUrls, ['https://example.com/p1.jpg']);

      final cached = await cache.readAll();
      expect(cached, hasLength(1));
      expect(cached.first.posterLocalPath, '/local/posters/a1.jpg');
    });

    test('offline reads from cached_agenda without calling remote', () async {
      final now = DateTime.utc(2026, 12, 14, 10, 0);
      final cachedItem = _makeAgenda(
        id: 'a1',
        mulai: now.add(const Duration(days: 2)),
        selesai: now.add(const Duration(days: 2, hours: 3)),
        posterUrl: 'https://example.com/p1.jpg',
        posterLocalPath: '/local/posters/a1.jpg',
      );

      final remote = _FakeRemoteDataSource();
      final cache = _InMemoryLocalCache([cachedItem]);
      final posterStorage = _FakePosterStorage()
        ..existingPaths.add('/local/posters/a1.jpg');

      final repo = SupabaseAgendaRepository(
        remoteDataSource: remote,
        localCache: cache,
        posterStorage: posterStorage,
        isOnlineChecker: () async => false,
        nowProvider: () => now,
      );

      final result = await repo.fetchAgendas();

      expect(remote.callCount, 0);
      expect(result.isFromCache, isTrue);
      expect(result.agendas, hasLength(1));
      expect(result.agendas.first.posterLocalPath, '/local/posters/a1.jpg');
    });

    test('cleans up Selesai agendas older than 30 days and deletes local poster',
        () async {
      final now = DateTime.utc(2026, 12, 14, 10, 0);
      final expiredAgenda = _makeAgenda(
        id: 'old',
        mulai: now.subtract(const Duration(days: 32)),
        selesai: now.subtract(const Duration(days: 31)),
        posterUrl: 'https://example.com/old.jpg',
        posterLocalPath: '/local/posters/old.jpg',
      );
      final recentAgenda = _makeAgenda(
        id: 'recent',
        mulai: now.subtract(const Duration(days: 10)),
        selesai: now.subtract(const Duration(days: 9)),
        posterUrl: 'https://example.com/recent.jpg',
        posterLocalPath: '/local/posters/recent.jpg',
      );

      final cache = _InMemoryLocalCache([expiredAgenda, recentAgenda]);
      final posterStorage = _FakePosterStorage()
        ..existingPaths.addAll([
          '/local/posters/old.jpg',
          '/local/posters/recent.jpg',
        ]);

      final repo = SupabaseAgendaRepository(
        remoteDataSource: _FakeRemoteDataSource(),
        localCache: cache,
        posterStorage: posterStorage,
        isOnlineChecker: () async => false,
        nowProvider: () => now,
      );

      final result = await repo.fetchAgendas();

      expect(result.agendas.map((a) => a.id), ['recent']);
      expect(posterStorage.deletedPaths, ['/local/posters/old.jpg']);
      expect((await cache.readAll()).map((a) => a.id), ['recent']);
    });

    test('throws AgendaFailure when online fetch fails and cache is empty',
        () async {
      final repo = SupabaseAgendaRepository(
        remoteDataSource: _FakeRemoteDataSource(error: Exception('network')),
        localCache: _InMemoryLocalCache(),
        posterStorage: _FakePosterStorage(),
        isOnlineChecker: () async => true,
        nowProvider: () => DateTime.utc(2026, 12, 14, 10, 0),
      );

      expect(
        () => repo.fetchAgendas(),
        throwsA(isA<AgendaFailure>()),
      );
    });

    test('same posterUrl is not re-downloaded when local poster exists',
        () async {
      final now = DateTime.utc(2026, 12, 14, 10, 0);
      final cachedItem = _makeAgenda(
        id: 'a1',
        mulai: now.add(const Duration(days: 1)),
        selesai: now.add(const Duration(days: 1, hours: 2)),
        posterUrl: 'https://example.com/p1.jpg',
        posterLocalPath: '/local/posters/a1_p1.jpg',
      );
      final remoteItem = _makeAgenda(
        id: 'a1',
        mulai: now.add(const Duration(days: 1)),
        selesai: now.add(const Duration(days: 1, hours: 2)),
        posterUrl: 'https://example.com/p1.jpg',
      );

      final posterStorage = _FakePosterStorage()
        ..existingPaths.add('/local/posters/a1_p1.jpg');
      final repo = SupabaseAgendaRepository(
        remoteDataSource: _FakeRemoteDataSource(agendas: [remoteItem]),
        localCache: _InMemoryLocalCache([cachedItem]),
        posterStorage: posterStorage,
        isOnlineChecker: () async => true,
        nowProvider: () => now,
      );

      final result = await repo.fetchAgendas();

      expect(posterStorage.downloadedUrls, isEmpty);
      expect(result.agendas.single.posterLocalPath, '/local/posters/a1_p1.jpg');
    });
  });

  group('LocalPosterStorage.downloadPoster', () {
    test(
        'different URLs produce different local paths and clean up old poster after new save',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('agenda_poster_dl_');
      addTearDown(() {
        try {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async => server.close(force: true));
      server.listen((req) async {
        if (req.uri.path.endsWith('fail.jpg')) {
          req.response.statusCode = HttpStatus.internalServerError;
          await req.response.close();
          return;
        }
        req.response.statusCode = HttpStatus.ok;
        req.response.add([1, 2, 3, 4]);
        await req.response.close();
      });

      final storage = LocalPosterStorage(
        baseDirectoryProvider: () async => tempDir,
      );

      final path1 = await storage.downloadPoster(
        agendaId: 'a1',
        posterUrl: 'http://127.0.0.1:${server.port}/poster_v1.jpg',
      );
      expect(path1, isNotNull);
      expect(path1!, endsWith('a1_poster_v1.jpg'));
      expect(File(path1).existsSync(), isTrue);

      // Failed download does not delete existing poster_v1 file.
      final failedPath = await storage.downloadPoster(
        agendaId: 'a1',
        posterUrl: 'http://127.0.0.1:${server.port}/fail.jpg',
      );
      expect(failedPath, isNull);
      expect(File(path1).existsSync(), isTrue);

      // New URL saves new file and deletes old poster_v1 file.
      final path2 = await storage.downloadPoster(
        agendaId: 'a1',
        posterUrl: 'http://127.0.0.1:${server.port}/poster_v2.jpg',
      );
      expect(path2, isNotNull);
      expect(path2!, endsWith('a1_poster_v2.jpg'));
      expect(path2, isNot(path1));
      expect(File(path2).existsSync(), isTrue);
      expect(File(path1).existsSync(), isFalse);
    });
  });
}
