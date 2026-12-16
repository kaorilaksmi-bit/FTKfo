import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../agenda/data/agenda.dart';

/// Kontrak penyimpanan poster lokal khusus untuk `Agenda Saya` (terpisah dari `cached_agenda`).
abstract class SavedPosterStorage {
  Future<String?> savePosterForAgenda(Agenda agenda);
  Future<void> deletePoster({required String agendaId, String? localPath});
}

/// Implementasi penyimpanan poster lokal di folder `<appDoc>/saved_posters`.
class LocalSavedPosterStorage implements SavedPosterStorage {
  LocalSavedPosterStorage({
    Future<Directory> Function()? baseDirectoryProvider,
    HttpClient Function()? httpClientFactory,
  })  : _baseDirProvider =
            baseDirectoryProvider ?? getApplicationDocumentsDirectory,
        _httpClientFactory = httpClientFactory ?? HttpClient.new;

  static const String _folderName = 'saved_posters';

  final Future<Directory> Function() _baseDirProvider;
  final HttpClient Function() _httpClientFactory;

  Future<Directory> _posterDir() async {
    final base = await _baseDirProvider();
    final dir = Directory(p.join(base.path, _folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<String?> savePosterForAgenda(Agenda agenda) async {
    final dir = await _posterDir();
    final rawUrl = agenda.posterUrl?.trim();
    final urlUri =
        (rawUrl != null && rawUrl.isNotEmpty) ? Uri.tryParse(rawUrl) : null;

    // 1. Jika sudah ada salinan poster lokal yang valid (mis. dari cached_agenda), salin ke folder saved_posters.
    final sourcePath = agenda.posterLocalPath?.trim();
    if (sourcePath != null && sourcePath.isNotEmpty) {
      final sourceFile = File(sourcePath);
      if (await sourceFile.exists()) {
        final ext = p.extension(sourcePath).isEmpty
            ? '.jpg'
            : p.extension(sourcePath);
        final fileName = _buildSavedFileName(
          agendaId: agenda.id,
          urlPath: urlUri?.path,
          fallbackBase: p.basenameWithoutExtension(sourcePath),
          ext: ext,
        );
        final targetPath = p.join(dir.path, fileName);
        if (!p.equals(p.normalize(sourcePath), p.normalize(targetPath))) {
          await sourceFile.copy(targetPath);
        }
        await _deleteOldAgendaFiles(
          dir: dir,
          agendaId: agenda.id,
          keepPath: targetPath,
        );
        return targetPath;
      }
    }

    // 2. Jika belum ada file lokal, unduh dari posterUrl bila tersedia.
    if (urlUri == null || !urlUri.hasScheme) return null;

    final client = _httpClientFactory();
    try {
      final request = await client.getUrl(urlUri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final bytes = <int>[];
      await for (final chunk in response) {
        bytes.addAll(chunk);
      }
      if (bytes.isEmpty) return null;

      final ext = p.extension(urlUri.path).isEmpty
          ? '.jpg'
          : p.extension(urlUri.path);
      final fileName = _buildSavedFileName(
        agendaId: agenda.id,
        urlPath: urlUri.path,
        ext: ext,
      );
      final targetPath = p.join(dir.path, fileName);
      await File(targetPath).writeAsBytes(bytes, flush: true);
      await _deleteOldAgendaFiles(
        dir: dir,
        agendaId: agenda.id,
        keepPath: targetPath,
      );
      return targetPath;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> deletePoster({required String agendaId, String? localPath}) async {
    try {
      final dir = await _posterDir();
      final dirPath = p.normalize(dir.path);

      if (localPath != null && localPath.trim().isNotEmpty) {
        final candidate = p.normalize(localPath.trim());
        if (p.isWithin(dirPath, candidate)) {
          final file = File(candidate);
          if (await file.exists()) {
            await file.delete();
          }
          return;
        }
      }

      await for (final entity in dir.list()) {
        if (entity is File && _belongsToAgenda(entity.path, agendaId)) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }

  static bool _belongsToAgenda(String filePath, String agendaId) {
    final base = p.basenameWithoutExtension(filePath);
    return base == agendaId || base.startsWith('${agendaId}_');
  }

  static String _buildSavedFileName({
    required String agendaId,
    String? urlPath,
    String? fallbackBase,
    required String ext,
  }) {
    var rawBase = '';
    if (urlPath != null && urlPath.trim().isNotEmpty) {
      rawBase = p.basenameWithoutExtension(urlPath).trim();
    } else if (fallbackBase != null && fallbackBase.trim().isNotEmpty) {
      rawBase = fallbackBase.trim();
      if (rawBase.startsWith('${agendaId}_')) {
        rawBase = rawBase.substring(agendaId.length + 1);
      }
    }
    final safeBase = rawBase.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final token = safeBase.isEmpty ? 'poster' : safeBase;
    return '${agendaId}_$token$ext';
  }

  Future<void> _deleteOldAgendaFiles({
    required Directory dir,
    required String agendaId,
    required String keepPath,
  }) async {
    try {
      final normalizedKeep = p.normalize(keepPath);
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        if (p.equals(p.normalize(entity.path), normalizedKeep)) continue;
        if (_belongsToAgenda(entity.path, agendaId)) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}

/// Kontrak penyimpanan SQLite lokal (`app_prefs` dan `saved_agenda`).
abstract class SavedLocalStore {
  Future<String> getOrCreateDeviceId();
  Future<bool> getReminderEnabled();
  Future<void> setReminderEnabled(bool enabled);
  Future<List<Agenda>> readSavedAgendas();
  Future<void> upsertSavedAgenda(Agenda agenda);
  Future<void> deleteSavedAgenda(String agendaId);
}

/// Implementasi SQLite untuk tabel `app_prefs` dan `saved_agenda` (terpisah dari `cached_agenda`).
class SqliteSavedLocalStore implements SavedLocalStore {
  SqliteSavedLocalStore({this.openDb});

  static const String prefsTable = 'app_prefs';
  static const String savedTable = 'saved_agenda';
  static const String _dbFileName = 'ftkfo_saved.db';
  static const String _deviceIdKey = 'device_id';
  static const String _reminderEnabledKey = 'reminder_enabled';

  final Future<Database> Function()? openDb;
  Database? _db;

  Future<Database> _database() async {
    if (_db != null && _db!.isOpen) return _db!;

    if (openDb != null) {
      _db = await openDb!();
      return _db!;
    }

    final dbFolder = await getDatabasesPath();
    final dbPath = p.join(dbFolder, _dbFileName);
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $prefsTable (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $savedTable (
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
            updated_at TEXT NOT NULL,
            saved_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<String> getOrCreateDeviceId() async {
    final db = await _database();
    final rows = await db.query(
      prefsTable,
      where: 'key = ?',
      whereArgs: <Object?>[_deviceIdKey],
      limit: 1,
    );

    if (rows.isNotEmpty) {
      final existing = (rows.first['value'] as String?)?.trim() ?? '';
      if (existing.isNotEmpty) return existing;
    }

    final generated = _generateUuidV4();
    await db.insert(
      prefsTable,
      <String, Object?>{'key': _deviceIdKey, 'value': generated},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return generated;
  }

  @override
  Future<bool> getReminderEnabled() async {
    final db = await _database();
    final rows = await db.query(
      prefsTable,
      where: 'key = ?',
      whereArgs: <Object?>[_reminderEnabledKey],
      limit: 1,
    );
    if (rows.isEmpty) return true;
    final raw = (rows.first['value'] as String?)?.trim().toLowerCase();
    return raw != 'false' && raw != '0';
  }

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    final db = await _database();
    await db.insert(
      prefsTable,
      <String, Object?>{
        'key': _reminderEnabledKey,
        'value': enabled ? 'true' : 'false',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Agenda>> readSavedAgendas() async {
    final db = await _database();
    final rows = await db.query(savedTable);
    final items = rows.map(Agenda.fromMap).toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));
    return items;
  }

  @override
  Future<void> upsertSavedAgenda(Agenda agenda) async {
    final db = await _database();
    final map = Map<String, Object?>.from(agenda.toCacheMap())
      ..['saved_at'] = DateTime.now().toUtc().toIso8601String();
    await db.insert(
      savedTable,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteSavedAgenda(String agendaId) async {
    final db = await _database();
    await db.delete(
      savedTable,
      where: 'id = ?',
      whereArgs: <Object?>[agendaId],
    );
  }

  static String _generateUuidV4() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20, 32)}';
  }
}
