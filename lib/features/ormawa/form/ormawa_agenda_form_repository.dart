import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../agenda/data/agenda.dart';

/// Kegagalan saat menyimpan atau mengubah agenda ormawa.
class OrmawaAgendaFormFailure implements Exception {
  const OrmawaAgendaFormFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak repository untuk tambah dan ubah agenda milik ormawa yang login.
abstract class OrmawaAgendaFormRepository {
  Future<String> uploadPoster({
    required Uint8List bytes,
    required String extension,
  });

  Future<void> deletePosterByUrl(String posterUrl);

  Future<Agenda> createAgenda({
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
    double? lat,
    double? lng,
    String? posterUrl,
  });

  Future<Agenda> updateAgenda({
    required String agendaId,
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
    double? lat,
    double? lng,
    String? posterUrl,
  });
}

/// Implementasi [OrmawaAgendaFormRepository] berbasis Supabase.
class SupabaseOrmawaAgendaFormRepository implements OrmawaAgendaFormRepository {
  SupabaseOrmawaAgendaFormRepository([this._client]);

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? SupabaseService.client;

  Future<String> _getMyOrmawaId() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const OrmawaAgendaFormFailure(
        'Sesi ormawa tidak ditemukan. Silakan login kembali.',
      );
    }

    final ormawaRow = await _supabase
        .from('ormawa')
        .select('id')
        .eq('owner_id', user.id)
        .maybeSingle();

    if (ormawaRow == null) {
      throw const OrmawaAgendaFormFailure(
        'Akun ini belum terhubung ke ormawa mana pun.',
      );
    }
    return ormawaRow['id'] as String;
  }

  static const int maxPosterBytes = 1048576; // 1 MB
  static const Map<String, String> _allowedContentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  @override
  Future<String> uploadPoster({
    required Uint8List bytes,
    required String extension,
  }) async {
    final ext = extension.toLowerCase().replaceAll('.', '');
    final contentType = _allowedContentTypes[ext];
    if (contentType == null) {
      throw const OrmawaAgendaFormFailure(
        'Format poster harus JPEG, PNG, atau WebP.',
      );
    }
    if (bytes.lengthInBytes > maxPosterBytes) {
      throw const OrmawaAgendaFormFailure(
        'Ukuran poster maksimal 1 MB.',
      );
    }

    try {
      final ormawaId = await _getMyOrmawaId();
      final path = '$ormawaId/${DateTime.now().millisecondsSinceEpoch}.$ext';
      await _supabase.storage.from('poster').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: true),
          );
      return _supabase.storage.from('poster').getPublicUrl(path);
    } on OrmawaAgendaFormFailure {
      rethrow;
    } on SocketException {
      throw const OrmawaAgendaFormFailure(
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    } on StorageException {
      throw const OrmawaAgendaFormFailure('Gagal mengunggah poster agenda.');
    } catch (_) {
      throw const OrmawaAgendaFormFailure(
        'Terjadi kesalahan saat mengunggah poster.',
      );
    }
  }

  @override
  Future<void> deletePosterByUrl(String posterUrl) async {
    const marker = '/object/public/poster/';
    final idx = posterUrl.indexOf(marker);
    if (idx == -1) return;
    final path = posterUrl.substring(idx + marker.length);
    if (path.isEmpty) return;
    try {
      await _supabase.storage.from('poster').remove([path]);
    } catch (_) {
      // Abaikan kegagalan hapus file lama agar tidak memblokir alur utama.
    }
  }

  @override
  Future<Agenda> createAgenda({
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
    double? lat,
    double? lng,
    String? posterUrl,
  }) async {
    try {
      final ormawaId = await _getMyOrmawaId();
      final payload = <String, dynamic>{
        'ormawa_id': ormawaId,
        'judul': judul,
        'deskripsi': deskripsi,
        'mulai': mulaiUtc.toUtc().toIso8601String(),
        'selesai': selesaiUtc.toUtc().toIso8601String(),
        'lokasi': lokasi,
        'lat': lat,
        'lng': lng,
      };
      if (posterUrl != null) {
        payload['poster_url'] = posterUrl;
      }
      final rows = await _supabase
          .from('agenda')
          .insert(payload)
          .select('*, ormawa(nama)');

      if ((rows as List<dynamic>).isEmpty) {
        throw const OrmawaAgendaFormFailure('Akses ditolak');
      }
      return Agenda.fromMap(Map<String, dynamic>.from(rows.first as Map));
    } on OrmawaAgendaFormFailure {
      rethrow;
    } on SocketException {
      throw const OrmawaAgendaFormFailure(
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    } on PostgrestException catch (e) {
      throw OrmawaAgendaFormFailure('Gagal menyimpan agenda: ${e.message}');
    } catch (e) {
      throw OrmawaAgendaFormFailure(
        'Terjadi kesalahan saat menyimpan agenda: $e',
      );
    }
  }

  @override
  Future<Agenda> updateAgenda({
    required String agendaId,
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
    double? lat,
    double? lng,
    String? posterUrl,
  }) async {
    try {
      final ormawaId = await _getMyOrmawaId();
      final payload = <String, dynamic>{
        'judul': judul,
        'deskripsi': deskripsi,
        'mulai': mulaiUtc.toUtc().toIso8601String(),
        'selesai': selesaiUtc.toUtc().toIso8601String(),
        'lokasi': lokasi,
        'lat': lat,
        'lng': lng,
      };
      if (posterUrl != null) {
        payload['poster_url'] = posterUrl;
      }
      final rows = await _supabase
          .from('agenda')
          .update(payload)
          .eq('id', agendaId)
          .eq('ormawa_id', ormawaId)
          .select('*, ormawa(nama)');

      if ((rows as List<dynamic>).isEmpty) {
        throw const OrmawaAgendaFormFailure('Akses ditolak');
      }
      return Agenda.fromMap(Map<String, dynamic>.from(rows.first as Map));
    } on OrmawaAgendaFormFailure {
      rethrow;
    } on SocketException {
      throw const OrmawaAgendaFormFailure(
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    } on PostgrestException catch (e) {
      throw OrmawaAgendaFormFailure('Gagal memperbarui agenda: ${e.message}');
    } catch (e) {
      throw OrmawaAgendaFormFailure(
        'Terjadi kesalahan saat memperbarui agenda: $e',
      );
    }
  }
}
