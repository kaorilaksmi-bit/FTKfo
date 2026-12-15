import 'dart:io';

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
  Future<Agenda> createAgenda({
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
  });

  Future<Agenda> updateAgenda({
    required String agendaId,
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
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

  @override
  Future<Agenda> createAgenda({
    required String judul,
    required String deskripsi,
    required DateTime mulaiUtc,
    required DateTime selesaiUtc,
    required String lokasi,
  }) async {
    try {
      final ormawaId = await _getMyOrmawaId();
      final rows = await _supabase
          .from('agenda')
          .insert({
            'ormawa_id': ormawaId,
            'judul': judul,
            'deskripsi': deskripsi,
            'mulai': mulaiUtc.toUtc().toIso8601String(),
            'selesai': selesaiUtc.toUtc().toIso8601String(),
            'lokasi': lokasi,
          })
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
    } on PostgrestException {
      throw const OrmawaAgendaFormFailure('Gagal menyimpan agenda.');
    } catch (_) {
      throw const OrmawaAgendaFormFailure(
        'Terjadi kesalahan saat menyimpan agenda.',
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
  }) async {
    try {
      final ormawaId = await _getMyOrmawaId();
      final rows = await _supabase
          .from('agenda')
          .update({
            'judul': judul,
            'deskripsi': deskripsi,
            'mulai': mulaiUtc.toUtc().toIso8601String(),
            'selesai': selesaiUtc.toUtc().toIso8601String(),
            'lokasi': lokasi,
          })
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
    } on PostgrestException {
      throw const OrmawaAgendaFormFailure('Gagal memperbarui agenda.');
    } catch (_) {
      throw const OrmawaAgendaFormFailure(
        'Terjadi kesalahan saat memperbarui agenda.',
      );
    }
  }
}
