import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../agenda/data/agenda.dart';
import 'ormawa_agenda_item.dart';

/// Hasil data dashboard untuk ormawa yang sedang login.
class OrmawaDashboardData {
  const OrmawaDashboardData({
    required this.ormawaId,
    required this.ormawaNama,
    this.logoUrl,
    required this.agendas,
  });

  final String ormawaId;
  final String ormawaNama;
  final String? logoUrl;
  final List<OrmawaAgendaItem> agendas;
}

/// Kegagalan saat memuat data Dashboard Ormawa.
class OrmawaDashboardFailure implements Exception {
  const OrmawaDashboardFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak repository untuk mengambil dan menghapus data Dashboard Ormawa.
abstract class OrmawaDashboardRepository {
  Future<OrmawaDashboardData> fetchMyDashboard();

  Future<void> deleteAgenda({
    required String agendaId,
    String? posterUrl,
  });
}

/// Implementasi [OrmawaDashboardRepository] berbasis Supabase.
class SupabaseOrmawaDashboardRepository implements OrmawaDashboardRepository {
  SupabaseOrmawaDashboardRepository([this._client]);

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? SupabaseService.client;

  @override
  Future<OrmawaDashboardData> fetchMyDashboard() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const OrmawaDashboardFailure(
        'Sesi ormawa tidak ditemukan. Silakan login kembali.',
      );
    }

    try {
      final ormawaRow = await _supabase
          .from('ormawa')
          .select('id, nama, logo_url')
          .eq('owner_id', user.id)
          .maybeSingle();

      if (ormawaRow == null) {
        throw const OrmawaDashboardFailure(
          'Akun ini belum terhubung ke ormawa mana pun.',
        );
      }

      final ormawaId = ormawaRow['id'] as String;
      final ormawaNama = ormawaRow['nama'] as String;
      final logoUrl = ormawaRow['logo_url'] as String?;

      final agendaRows = await _supabase
          .from('agenda')
          .select('*, ormawa(nama)')
          .eq('ormawa_id', ormawaId)
          .order('mulai', ascending: true);

      final agendas = (agendaRows as List<dynamic>)
          .map((row) => Agenda.fromMap(Map<String, dynamic>.from(row as Map)))
          .toList();

      final countsById = <String, int>{};
      if (agendas.isNotEmpty) {
        final agendaIds = agendas.map((a) => a.id).toList();
        final countsRaw = await _supabase.rpc<List<dynamic>>(
          'get_tertarik_counts',
          params: {'p_agenda_ids': agendaIds},
        );
        for (final row in countsRaw) {
          final map = Map<String, dynamic>.from(row as Map);
          final id = map['agenda_id'] as String?;
          final count = (map['jumlah'] as num?)?.toInt() ?? 0;
          if (id != null) {
            countsById[id] = count;
          }
        }
      }

      final items = agendas
          .map(
            (agenda) => OrmawaAgendaItem(
              agenda: agenda,
              tertarikCount: countsById[agenda.id] ?? 0,
              isDraft: false,
            ),
          )
          .toList();

      return OrmawaDashboardData(
        ormawaId: ormawaId,
        ormawaNama: ormawaNama,
        logoUrl: logoUrl,
        agendas: items,
      );
    } on OrmawaDashboardFailure {
      rethrow;
    } on SocketException {
      throw const OrmawaDashboardFailure(
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    } on PostgrestException {
      throw const OrmawaDashboardFailure(
        'Gagal memuat agenda ormawa.',
      );
    } catch (_) {
      throw const OrmawaDashboardFailure(
        'Terjadi kesalahan saat memuat agenda ormawa.',
      );
    }
  }

  @override
  Future<void> deleteAgenda({
    required String agendaId,
    String? posterUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const OrmawaDashboardFailure(
        'Sesi ormawa tidak ditemukan. Silakan login kembali.',
      );
    }

    try {
      final ormawaRow = await _supabase
          .from('ormawa')
          .select('id')
          .eq('owner_id', user.id)
          .maybeSingle();

      if (ormawaRow == null) {
        throw const OrmawaDashboardFailure(
          'Akun ini belum terhubung ke ormawa mana pun.',
        );
      }

      final ormawaId = ormawaRow['id'] as String;
      // Hapus baris agenda dulu dengan .select() agar jika ditolak RLS,
      // file poster di Storage tidak ikut terhapus.
      final deletedRows = await _supabase
          .from('agenda')
          .delete()
          .eq('id', agendaId)
          .eq('ormawa_id', ormawaId)
          .select('id');

      if ((deletedRows as List<dynamic>).isEmpty) {
        throw const OrmawaDashboardFailure('Akses ditolak');
      }

      if (posterUrl != null && posterUrl.isNotEmpty) {
        const marker = '/object/public/poster/';
        final idx = posterUrl.indexOf(marker);
        if (idx != -1) {
          final path = posterUrl.substring(idx + marker.length);
          if (path.isNotEmpty) {
            try {
              await _supabase.storage.from('poster').remove([path]);
            } catch (_) {
              // Abaikan error hapus file agar penghapusan agenda tetap sukses.
            }
          }
        }
      }
    } on OrmawaDashboardFailure {
      rethrow;
    } on SocketException {
      throw const OrmawaDashboardFailure(
        'Tidak dapat terhubung ke internet. Periksa koneksi Anda.',
      );
    } on PostgrestException {
      throw const OrmawaDashboardFailure('Gagal menghapus agenda.');
    } catch (_) {
      throw const OrmawaDashboardFailure(
        'Terjadi kesalahan saat menghapus agenda.',
      );
    }
  }
}
