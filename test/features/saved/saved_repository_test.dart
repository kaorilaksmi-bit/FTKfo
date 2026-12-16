import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/saved/data/saved_local_store.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';

class _InMemorySavedLocalStore implements SavedLocalStore {
  String? deviceId;
  bool reminderEnabled = true;
  int generateCount = 0;
  final Map<String, Agenda> saved = <String, Agenda>{};

  @override
  Future<bool> getReminderEnabled() async => reminderEnabled;

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    reminderEnabled = enabled;
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    if (deviceId == null) {
      generateCount++;
      deviceId = 'device-uuid-$generateCount';
    }
    return deviceId!;
  }

  @override
  Future<List<Agenda>> readSavedAgendas() async {
    final list = saved.values.toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));
    return list;
  }

  @override
  Future<void> upsertSavedAgenda(Agenda agenda) async {
    saved[agenda.id] = agenda;
  }

  @override
  Future<void> deleteSavedAgenda(String agendaId) async {
    saved.remove(agendaId);
  }
}

class _FakePosterStorage implements SavedPosterStorage {
  final List<String> savedIds = <String>[];
  final List<String> deletedIds = <String>[];

  @override
  Future<String?> savePosterForAgenda(Agenda agenda) async {
    savedIds.add(agenda.id);
    return '/saved_posters/${agenda.id}.jpg';
  }

  @override
  Future<void> deletePoster({required String agendaId, String? localPath}) async {
    deletedIds.add(agendaId);
  }
}

class _FakeSavedRemoteDataSource implements SavedRemoteDataSource {
  ToggleTertarikResult? toggleResult;
  Object? toggleError;
  Map<String, int> counts = <String, int>{};
  List<Agenda> remoteAgendas = <Agenda>[];
  Object? fetchAgendasError;

  @override
  Future<ToggleTertarikResult> toggleTertarik({
    required String agendaId,
    required String deviceId,
  }) async {
    if (toggleError != null) throw toggleError!;
    return toggleResult ?? const ToggleTertarikResult(tertarik: true, total: 1);
  }

  @override
  Future<Map<String, int>> fetchTertarikCounts() async => counts;

  @override
  Future<List<Agenda>> fetchAgendasByIds(List<String> ids) async {
    if (fetchAgendasError != null) throw fetchAgendasError!;
    return remoteAgendas.where((a) => ids.contains(a.id)).toList();
  }
}

Agenda _sampleAgenda(String id, {String judul = 'Pelatihan', DateTime? updatedAt}) {
  final start = DateTime.utc(2026, 12, 20, 1, 0);
  return Agenda(
    id: id,
    ormawaId: 'o1',
    ormawaNama: 'HMJ TI',
    judul: judul,
    deskripsi: 'Deskripsi',
    mulai: start,
    selesai: start.add(const Duration(hours: 2)),
    lokasi: 'Aula FTK',
    posterUrl: 'https://contoh.supabase.co/poster/$id.jpg',
    updatedAt: updatedAt ?? start,
  );
}

void main() {
  group('SupabaseSavedRepository', () {
    test('device_id remains identical across repeated calls', () async {
      final local = _InMemorySavedLocalStore();
      final repo = SupabaseSavedRepository(
        remoteDataSource: _FakeSavedRemoteDataSource(),
        localStore: local,
        posterStorage: _FakePosterStorage(),
      );

      final first = await repo.getOrCreateDeviceId();
      final second = await repo.getOrCreateDeviceId();

      expect(first, isNotEmpty);
      expect(second, first);
      expect(local.generateCount, 1);
    });

    test('toggleTertarik saves locally when server returns true and deletes when false',
        () async {
      final local = _InMemorySavedLocalStore();
      final poster = _FakePosterStorage();
      final remote = _FakeSavedRemoteDataSource();
      final repo = SupabaseSavedRepository(
        remoteDataSource: remote,
        localStore: local,
        posterStorage: poster,
      );
      final agenda = _sampleAgenda('a1');

      remote.toggleResult = const ToggleTertarikResult(tertarik: true, total: 5);
      final saveRes = await repo.toggleTertarik(agenda);
      expect(saveRes.tertarik, isTrue);
      expect(saveRes.total, 5);
      expect((await repo.readSavedAgendas()).length, 1);
      expect(poster.savedIds, ['a1']);

      remote.toggleResult = const ToggleTertarikResult(tertarik: false, total: 4);
      final delRes = await repo.toggleTertarik(agenda);
      expect(delRes.tertarik, isFalse);
      expect(delRes.total, 4);
      expect(await repo.readSavedAgendas(), isEmpty);
      expect(poster.deletedIds, ['a1']);
    });

    test('toggleTertarik throws SavedFailure on connection error without altering local store',
        () async {
      final local = _InMemorySavedLocalStore();
      final agenda = _sampleAgenda('a1');
      await local.upsertSavedAgenda(agenda);

      final remote = _FakeSavedRemoteDataSource()
        ..toggleError = const SocketException('No internet');
      final repo = SupabaseSavedRepository(
        remoteDataSource: remote,
        localStore: local,
        posterStorage: _FakePosterStorage(),
      );

      await expectLater(
        () => repo.toggleTertarik(agenda),
        throwsA(isA<SavedFailure>()),
      );
      expect((await repo.readSavedAgendas()).length, 1);
    });

    test('syncSavedAgendas keeps local data on connection failure, updates changed and deletes removed on success',
        () async {
      final local = _InMemorySavedLocalStore();
      final poster = _FakePosterStorage();
      final remote = _FakeSavedRemoteDataSource();
      final repo = SupabaseSavedRepository(
        remoteDataSource: remote,
        localStore: local,
        posterStorage: poster,
      );

      final a1 = _sampleAgenda('a1', judul: 'Judul Lama');
      final a2 = _sampleAgenda('a2', judul: 'Akan Dihapus');
      await local.upsertSavedAgenda(a1);
      await local.upsertSavedAgenda(a2);

      // 1. Gagal koneksi: tidak boleh menghapus apa pun.
      remote.fetchAgendasError = const SocketException('Offline');
      final offlineSync = await repo.syncSavedAgendas();
      expect(offlineSync.syncedFromServer, isFalse);
      expect(offlineSync.savedAgendas.length, 2);
      expect(offlineSync.removedAgendaIds, isEmpty);

      // 2. Online & sukses: a1 berubah judul, a2 tidak ada di server -> hapus a2.
      remote.fetchAgendasError = null;
      remote.remoteAgendas = [
        _sampleAgenda(
          'a1',
          judul: 'Judul Baru',
          updatedAt: DateTime.utc(2026, 12, 21, 1, 0),
        ),
      ];
      final onlineSync = await repo.syncSavedAgendas();
      expect(onlineSync.syncedFromServer, isTrue);
      expect(onlineSync.savedAgendas.length, 1);
      expect(onlineSync.savedAgendas.first.judul, 'Judul Baru');
      expect(onlineSync.updatedAgendas.map((e) => e.id).toList(), ['a1']);
      expect(onlineSync.removedAgendaIds, ['a2']);
      expect(poster.deletedIds, ['a2']);
    });

    test(
        'toggleTertarik (batal) dengan LocalSavedPosterStorage tidak menghapus cache agenda_posters',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('saved_repo_test_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final cacheDir = Directory('${tempDir.path}/agenda_posters')..createSync();
      final cacheFile = File('${cacheDir.path}/a1.jpg')
        ..writeAsBytesSync([1, 2, 3]);

      final posterStorage = LocalSavedPosterStorage(
        baseDirectoryProvider: () async => tempDir,
      );
      final local = _InMemorySavedLocalStore();
      final remote = _FakeSavedRemoteDataSource();
      final repo = SupabaseSavedRepository(
        remoteDataSource: remote,
        localStore: local,
        posterStorage: posterStorage,
      );

      final cachedAgenda = _sampleAgenda('a1').copyWith(
        posterLocalPath: cacheFile.path,
      );

      remote.toggleResult = const ToggleTertarikResult(tertarik: true, total: 1);
      await repo.toggleTertarik(cachedAgenda);
      final savedFile = File(local.saved['a1']!.posterLocalPath!);
      expect(await savedFile.exists(), isTrue);

      remote.toggleResult = const ToggleTertarikResult(tertarik: false, total: 0);
      await repo.toggleTertarik(cachedAgenda);

      expect(await cacheFile.exists(), isTrue);
      expect(await savedFile.exists(), isFalse);
    });
  });

  group('LocalSavedPosterStorage.deletePoster', () {
    test('tidak menghapus file di luar saved_posters dan menghapus salinan saved_posters',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('saved_poster_dir_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final outsideDir = Directory('${tempDir.path}/agenda_posters')
        ..createSync();
      final outsideFile = File('${outsideDir.path}/a1.jpg')
        ..writeAsBytesSync([9, 8, 7]);

      final savedDir = Directory('${tempDir.path}/saved_posters')
        ..createSync();
      final savedFile = File('${savedDir.path}/a1.jpg')
        ..writeAsBytesSync([4, 5, 6]);

      final storage = LocalSavedPosterStorage(
        baseDirectoryProvider: () async => tempDir,
      );

      await storage.deletePoster(agendaId: 'a1', localPath: outsideFile.path);

      expect(await outsideFile.exists(), isTrue);
      expect(await savedFile.exists(), isFalse);
    });

    test('savePosterForAgenda produces different path per URL and removes old file',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('saved_poster_url_');
      addTearDown(() {
        try {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async => server.close(force: true));
      server.listen((req) async {
        req.response.statusCode = HttpStatus.ok;
        req.response.add([1, 2, 3]);
        await req.response.close();
      });

      final storage = LocalSavedPosterStorage(
        baseDirectoryProvider: () async => tempDir,
      );

      final path1 = await storage.savePosterForAgenda(
        Agenda(
          id: 'a1',
          ormawaId: 'o1',
          judul: 'J',
          deskripsi: '',
          mulai: DateTime.utc(2026, 12, 20),
          selesai: DateTime.utc(2026, 12, 20, 2),
          lokasi: 'FTK',
          posterUrl: 'http://127.0.0.1:${server.port}/poster_1.jpg',
          updatedAt: DateTime.utc(2026, 12, 20),
        ),
      );
      expect(path1, isNotNull);
      expect(path1!, endsWith('a1_poster_1.jpg'));
      expect(File(path1).existsSync(), isTrue);

      final path2 = await storage.savePosterForAgenda(
        Agenda(
          id: 'a1',
          ormawaId: 'o1',
          judul: 'J',
          deskripsi: '',
          mulai: DateTime.utc(2026, 12, 20),
          selesai: DateTime.utc(2026, 12, 20, 2),
          lokasi: 'FTK',
          posterUrl: 'http://127.0.0.1:${server.port}/poster_2.jpg',
          updatedAt: DateTime.utc(2026, 12, 20),
        ),
      );
      expect(path2, isNotNull);
      expect(path2!, endsWith('a1_poster_2.jpg'));
      expect(path2, isNot(path1));
      expect(File(path2).existsSync(), isTrue);
      expect(File(path1).existsSync(), isFalse);

      // deletePoster recognizes <agendaId>_... name inside saved_posters.
      await storage.deletePoster(agendaId: 'a1');
      expect(File(path2).existsSync(), isFalse);
    });
  });
}
