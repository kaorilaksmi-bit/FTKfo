import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import 'agenda.dart';
import 'ormawa_summary.dart';

/// Pengecualian domain saat memuat atau menyinkronkan data agenda.
class AgendaFailure implements Exception {
  const AgendaFailure(this.message);

  final String message;

  @override
  String toString() => 'AgendaFailure: $message';
}

/// Hasil pengambilan daftar agenda beserta penanda sumber cache.
class AgendaFetchResult {
  const AgendaFetchResult({
    required this.agendas,
    required this.isFromCache,
  });

  final List<Agenda> agendas;
  final bool isFromCache;
}

/// Kontrak repositori agenda (`Screen -> Provider -> Repository`).
abstract class AgendaRepository {
  /// Mengambil daftar agenda dari Supabase (saat online) atau `cached_agenda` (saat offline).
  Future<AgendaFetchResult> fetchAgendas();

  /// Mengambil daftar profil ringkas ormawa (`id`, `nama`, `logo_url`, `updated_at`).
  Future<List<OrmawaSummary>> fetchOrmawaList() async =>
      const <OrmawaSummary>[];

  /// Menghapus seluruh cache agenda (`cached_agenda`) dan file poster cache lokal.
  Future<void> clearCache() async {}
}

/// Kontrak sumber data jarak jauh untuk agenda.
abstract class AgendaRemoteDataSource {
  Future<List<Agenda>> fetchPublicAgendas();

  /// Mengambil daftar ormawa publik dari tabel `ormawa`.
  Future<List<OrmawaSummary>> fetchPublicOrmawa() async =>
      const <OrmawaSummary>[];
}

/// Implementasi Supabase untuk membaca tabel publik `agenda`.
class SupabaseAgendaRemoteDataSource implements AgendaRemoteDataSource {
  SupabaseAgendaRemoteDataSource({this.client});

  final SupabaseClient? client;

  SupabaseClient get _supabase => client ?? SupabaseService.client;

  @override
  Future<List<Agenda>> fetchPublicAgendas() async {
    final rows = await _supabase
        .from('agenda')
        .select('*, ormawa(nama)')
        .order('mulai', ascending: true);

    return rows
        .map((row) => Agenda.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  @override
  Future<List<OrmawaSummary>> fetchPublicOrmawa() async {
    final rows = await _supabase
        .from('ormawa')
        .select('id, nama, logo_url, updated_at');

    return rows
        .map((row) => OrmawaSummary.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}

/// Kontrak cache lokal SQLite (`cached_agenda`) dan file poster offline.
abstract class AgendaLocalCache {
  Future<List<Agenda>> readAll();
  Future<void> replaceAll(List<Agenda> agendas);
  Future<void> deleteByIds(List<String> ids);
  Future<void> clear();
}

/// Implementasi SQLite untuk tabel `cached_agenda`.
class SqliteAgendaLocalCache implements AgendaLocalCache {
  SqliteAgendaLocalCache({this.openDb});

  static const String tableName = 'cached_agenda';
  static const String _dbFileName = 'ftkfo_agenda_cache.db';

  final Future<Database> Function()? openDb;
  Database? _db;

  Future<Database> _getDb() async {
    if (_db != null) return _db!;
    if (openDb != null) {
      _db = await openDb!();
      return _db!;
    }
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbFileName);
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $tableName (
            id TEXT PRIMARY KEY,
            ormawa_id TEXT NOT NULL,
            ormawa_nama TEXT,
            judul TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            mulai TEXT NOT NULL,
            selesai TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            lat REAL,
            lng REAL,
            poster_url TEXT,
            poster_local_path TEXT,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<List<Agenda>> readAll() async {
    final db = await _getDb();
    final rows = await db.query(tableName, orderBy: 'mulai ASC');
    return rows.map((row) => Agenda.fromMap(row)).toList();
  }

  @override
  Future<void> replaceAll(List<Agenda> agendas) async {
    final db = await _getDb();
    await db.transaction((txn) async {
      await txn.delete(tableName);
      for (final agenda in agendas) {
        await txn.insert(
          tableName,
          agenda.toCacheMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> deleteByIds(List<String> ids) async {
    if (ids.isEmpty) return;
    final db = await _getDb();
    final placeholders = List.filled(ids.length, '?').join(', ');
    await db.delete(
      tableName,
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  @override
  Future<void> clear() async {
    final db = await _getDb();
    await db.delete(tableName);
  }
}

/// Kontrak pengunduh dan penyimpan poster lokal.
abstract class PosterStorage {
  Future<String?> downloadPoster({
    required String agendaId,
    required String posterUrl,
  });

  Future<bool> exists(String path);
  Future<void> deleteFile(String path);
  Future<void> clearAll();
}

/// Implementasi [PosterStorage] menggunakan `HttpClient` dan `path_provider`.
class LocalPosterStorage implements PosterStorage {
  LocalPosterStorage({
    Future<Directory> Function()? baseDirectoryProvider,
    HttpClient Function()? httpClientFactory,
  })  : _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationSupportDirectory,
        _httpClientFactory = httpClientFactory ?? HttpClient.new;

  final Future<Directory> Function() _baseDirectoryProvider;
  final HttpClient Function() _httpClientFactory;

  @override
  Future<String?> downloadPoster({
    required String agendaId,
    required String posterUrl,
  }) async {
    final uri = Uri.tryParse(posterUrl);
    if (uri == null || !uri.hasScheme) return null;

    final client = _httpClientFactory();
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final bytes = await response.fold<List<int>>(
        <int>[],
        (buffer, chunk) => buffer..addAll(chunk),
      );
      if (bytes.isEmpty) return null;

      final baseDir = await _baseDirectoryProvider();
      final posterDir = Directory(p.join(baseDir.path, 'agenda_posters'));
      if (!await posterDir.exists()) {
        await posterDir.create(recursive: true);
      }

      final ext = _extractExtension(uri.path);
      final fileName = _buildPosterFileName(agendaId, uri.path, ext);
      final filePath = p.join(posterDir.path, fileName);
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      await _deleteOtherAgendaPosters(
        posterDir: posterDir,
        agendaId: agendaId,
        keepPath: filePath,
      );
      return filePath;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final baseDir = await _baseDirectoryProvider();
      final posterDir = Directory(p.join(baseDir.path, 'agenda_posters'));
      if (await posterDir.exists()) {
        await posterDir.delete(recursive: true);
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  String _extractExtension(String urlPath) {
    final ext = p.extension(urlPath).toLowerCase();
    if (ext == '.jpg' || ext == '.jpeg' || ext == '.png' || ext == '.webp') {
      return ext;
    }
    return '.jpg';
  }

  String _buildPosterFileName(String agendaId, String urlPath, String ext) {
    final rawBase = p.basenameWithoutExtension(urlPath).trim();
    final safeBase = rawBase.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final token = safeBase.isEmpty ? 'poster' : safeBase;
    return '${agendaId}_$token$ext';
  }

  Future<void> _deleteOtherAgendaPosters({
    required Directory posterDir,
    required String agendaId,
    required String keepPath,
  }) async {
    try {
      final normalizedKeep = p.normalize(keepPath);
      await for (final entity in posterDir.list()) {
        if (entity is! File) continue;
        if (p.equals(p.normalize(entity.path), normalizedKeep)) continue;
        final base = p.basenameWithoutExtension(entity.path);
        if (base == agendaId || base.startsWith('${agendaId}_')) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}

/// Implementasi [AgendaRepository] dengan sinkronisasi Supabase dan cache SQLite.
class SupabaseAgendaRepository implements AgendaRepository {
  SupabaseAgendaRepository({
    AgendaRemoteDataSource? remoteDataSource,
    AgendaLocalCache? localCache,
    PosterStorage? posterStorage,
    Future<bool> Function()? isOnlineChecker,
    DateTime Function()? nowProvider,
  })  : _remote = remoteDataSource ?? SupabaseAgendaRemoteDataSource(),
        _cache = localCache ?? SqliteAgendaLocalCache(),
        _posterStorage = posterStorage ?? LocalPosterStorage(),
        _isOnlineChecker = isOnlineChecker ?? _defaultIsOnlineChecker,
        _nowProvider = nowProvider ?? DateTime.now;

  static const Duration _expiredRetention = Duration(days: 30);

  final AgendaRemoteDataSource _remote;
  final AgendaLocalCache _cache;
  final PosterStorage _posterStorage;
  final Future<bool> Function() _isOnlineChecker;
  final DateTime Function() _nowProvider;

  static Future<bool> _defaultIsOnlineChecker() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    final now = _nowProvider();
    final isOnline = await _isOnlineChecker();

    if (!isOnline) {
      final cached = await _readAndCleanCache(now);
      return AgendaFetchResult(agendas: cached, isFromCache: true);
    }

    try {
      final remoteAgendas = await _remote.fetchPublicAgendas();
      final existingCached = await _cache.readAll();
      final existingById = {for (final item in existingCached) item.id: item};

      final activeRemote = remoteAgendas
          .where((agenda) => !agenda.isExpiredAt(now, maxAge: _expiredRetention))
          .toList();

      final syncedAgendas = await _syncPosters(
        activeRemote,
        existingById: existingById,
      );

      await _deleteOrphanedPosters(
        previous: existingCached,
        current: syncedAgendas,
      );
      await _cache.replaceAll(syncedAgendas);

      syncedAgendas.sort((a, b) => a.mulai.compareTo(b.mulai));
      return AgendaFetchResult(agendas: syncedAgendas, isFromCache: false);
    } catch (_) {
      final cached = await _readAndCleanCache(now);
      if (cached.isNotEmpty) {
        return AgendaFetchResult(agendas: cached, isFromCache: true);
      }
      throw const AgendaFailure(
        'Gagal memuat agenda. Periksa koneksi internet Anda.',
      );
    }
  }

  @override
  Future<List<OrmawaSummary>> fetchOrmawaList() async {
    final isOnline = await _isOnlineChecker();
    if (!isOnline) {
      return const <OrmawaSummary>[];
    }

    try {
      return await _remote.fetchPublicOrmawa();
    } catch (_) {
      return const <OrmawaSummary>[];
    }
  }

  Future<List<Agenda>> _readAndCleanCache(DateTime now) async {
    final cached = await _cache.readAll();
    final expired = <Agenda>[];
    final valid = <Agenda>[];

    for (final agenda in cached) {
      if (agenda.isExpiredAt(now, maxAge: _expiredRetention)) {
        expired.add(agenda);
      } else {
        valid.add(agenda);
      }
    }

    if (expired.isNotEmpty) {
      await _cache.deleteByIds(expired.map((item) => item.id).toList());
      for (final item in expired) {
        final localPath = item.posterLocalPath;
        if (localPath != null && localPath.isNotEmpty) {
          await _posterStorage.deleteFile(localPath);
        }
      }
    }

    valid.sort((a, b) => a.mulai.compareTo(b.mulai));
    return valid;
  }

  Future<List<Agenda>> _syncPosters(
    List<Agenda> agendas, {
    required Map<String, Agenda> existingById,
  }) async {
    final synced = <Agenda>[];

    for (final agenda in agendas) {
      final url = agenda.posterUrl?.trim();
      if (url == null || url.isEmpty) {
        synced.add(agenda.copyWith(clearPosterLocalPath: true));
        continue;
      }

      final previous = existingById[agenda.id];
      final previousPath = previous?.posterLocalPath;
      if (previous != null &&
          previous.posterUrl == url &&
          previousPath != null &&
          previousPath.isNotEmpty &&
          await _posterStorage.exists(previousPath)) {
        synced.add(agenda.copyWith(posterLocalPath: previousPath));
        continue;
      }

      final downloadedPath = await _posterStorage.downloadPoster(
        agendaId: agenda.id,
        posterUrl: url,
      );
      synced.add(agenda.copyWith(posterLocalPath: downloadedPath));
    }

    return synced;
  }

  Future<void> _deleteOrphanedPosters({
    required List<Agenda> previous,
    required List<Agenda> current,
  }) async {
    final keptPaths = current
        .map((item) => item.posterLocalPath)
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toSet();

    for (final item in previous) {
      final path = item.posterLocalPath;
      if (path != null && path.isNotEmpty && !keptPaths.contains(path)) {
        await _posterStorage.deleteFile(path);
      }
    }
  }

  @override
  Future<void> clearCache() async {
    await _cache.clear();
    await _posterStorage.clearAll();
  }
}
