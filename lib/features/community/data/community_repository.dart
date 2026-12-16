import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import 'community_ormawa.dart';

/// Pengecualian ketika data ormawa gagal dimuat dari Supabase maupun cache lokal.
class CommunityFailure implements Exception {
  const CommunityFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak repositori untuk fitur `Community` (`Screen -> Provider -> Repository`).
abstract class CommunityRepository {
  /// Membaca cache lokal `cached_ormawa` dari SQLite.
  Future<List<CommunityOrmawa>> readCachedOrmawa();

  /// Mengambil daftar ormawa publik dari Supabase lalu memperbarui `cached_ormawa`.
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa();
}

/// Kontrak sumber data jarak jauh (Supabase) untuk tabel publik `ormawa`.
abstract class CommunityRemoteDataSource {
  Future<List<CommunityOrmawa>> fetchPublicOrmawa();
}

/// Implementasi Supabase untuk membaca kolom publik tabel `ormawa` (tanpa `owner_id`).
class SupabaseCommunityRemoteDataSource implements CommunityRemoteDataSource {
  SupabaseCommunityRemoteDataSource({this.client});

  final SupabaseClient? client;

  @override
  Future<List<CommunityOrmawa>> fetchPublicOrmawa() async {
    final supabase = client ?? SupabaseService.client;
    final response = await supabase
        .from('ormawa')
        .select('id, nama, deskripsi, logo_url, kontak, updated_at');

    final rows = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return rows.map(CommunityOrmawa.fromMap).toList();
  }
}

/// Kontrak cache lokal SQLite untuk tabel `cached_ormawa`.
abstract class CommunityLocalCache {
  Future<List<CommunityOrmawa>> readAll();
  Future<void> replaceAll(List<CommunityOrmawa> items);
}

/// Implementasi SQLite untuk tabel `cached_ormawa`.
class SqliteCommunityLocalCache implements CommunityLocalCache {
  SqliteCommunityLocalCache({this.openDb});

  static const String tableName = 'cached_ormawa';
  static const String _dbFileName = 'ftkfo_community_cache.db';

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
          CREATE TABLE IF NOT EXISTS $tableName (
            id TEXT PRIMARY KEY,
            nama TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            logo_url TEXT,
            kontak_json TEXT NOT NULL,
            updated_at TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<List<CommunityOrmawa>> readAll() async {
    final db = await _database();
    final rows = await db.query(tableName);
    return CommunityOrmawa.sortByDefaultOrder(
      rows.map(CommunityOrmawa.fromCacheMap).toList(),
    );
  }

  @override
  Future<void> replaceAll(List<CommunityOrmawa> items) async {
    final db = await _database();
    await db.transaction((txn) async {
      await txn.delete(tableName);
      for (final item in items) {
        await txn.insert(
          tableName,
          item.toCacheMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}

/// Repositori utama `Community` yang menggabungkan Supabase dan cache SQLite `cached_ormawa`.
class SupabaseCommunityRepository implements CommunityRepository {
  SupabaseCommunityRepository({
    CommunityRemoteDataSource? remoteDataSource,
    CommunityLocalCache? localCache,
  })  : _remote = remoteDataSource ?? SupabaseCommunityRemoteDataSource(),
        _cache = localCache ?? SqliteCommunityLocalCache();

  final CommunityRemoteDataSource _remote;
  final CommunityLocalCache _cache;

  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async {
    try {
      return await _cache.readAll();
    } catch (_) {
      return const <CommunityOrmawa>[];
    }
  }

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async {
    try {
      final fetched = await _remote.fetchPublicOrmawa();
      final sorted = CommunityOrmawa.sortByDefaultOrder(fetched);
      await _cache.replaceAll(sorted);
      return sorted;
    } on SocketException {
      throw const CommunityFailure(
        'Gagal memuat daftar ormawa. Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const CommunityFailure(
        'Koneksi habis waktu saat memuat daftar ormawa.',
      );
    } on PostgrestException catch (error) {
      throw CommunityFailure(
        error.message.trim().isEmpty
            ? 'Gagal memuat daftar ormawa dari server.'
            : error.message,
      );
    } catch (_) {
      throw const CommunityFailure(
        'Gagal memuat daftar ormawa. Silakan coba lagi.',
      );
    }
  }
}
