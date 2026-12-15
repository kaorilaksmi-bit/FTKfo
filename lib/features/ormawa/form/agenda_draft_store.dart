import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'agenda_draft.dart';

/// Kontrak penyimpanan 1 draft lokal agenda ormawa.
abstract class AgendaDraftStore {
  Future<AgendaDraft?> loadDraft();
  Future<void> saveDraft(AgendaDraft draft);
  Future<void> clearDraft();
}

/// Implementasi [AgendaDraftStore] menggunakan SQLite (`sqflite`).
class SqliteAgendaDraftStore implements AgendaDraftStore {
  // ignore: prefer_initializing_formals
  SqliteAgendaDraftStore({Database? database}) : _database = database;

  static const String _dbName = 'ftkfo_ormawa_draft.db';
  static const String _tableName = 'agenda_draft';

  Database? _database;

  Future<Database> _getDb() async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            tanggal_iso TEXT NOT NULL,
            jam_mulai TEXT NOT NULL,
            jam_selesai TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<AgendaDraft?> loadDraft() async {
    try {
      final db = await _getDb();
      final rows = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: ['active_draft'],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return AgendaDraft.fromMap(rows.first);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveDraft(AgendaDraft draft) async {
    try {
      final db = await _getDb();
      await db.insert(
        _tableName,
        draft.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {
      // Abaikan jika SQLite belum tersedia di platform desktop/web.
    }
  }

  @override
  Future<void> clearDraft() async {
    try {
      final db = await _getDb();
      await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: ['active_draft'],
      );
    } catch (_) {
      // Abaikan jika SQLite belum tersedia di platform desktop/web.
    }
  }
}
