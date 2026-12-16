import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../agenda/data/agenda.dart';
import 'saved_local_store.dart';

/// Pengecualian ketika operasi `Tertarik` atau sinkronisasi `Agenda Saya` gagal.
class SavedFailure implements Exception {
  const SavedFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Hasil RPC `toggle_tertarik(p_agenda_id, p_device_id)`.
class ToggleTertarikResult {
  const ToggleTertarikResult({
    required this.tertarik,
    required this.total,
  });

  final bool tertarik;
  final int total;
}

/// Hasil sinkronisasi `Agenda Saya` dengan server Supabase (dipakai juga oleh T15).
class SavedSyncResult {
  const SavedSyncResult({
    required this.savedAgendas,
    required this.updatedAgendas,
    required this.removedAgendaIds,
    required this.syncedFromServer,
  });

  final List<Agenda> savedAgendas;
  final List<Agenda> updatedAgendas;
  final List<String> removedAgendaIds;
  final bool syncedFromServer;
}

/// Kontrak sumber data jarak jauh Supabase untuk fitur `Tertarik` & `Agenda Saya`.
abstract class SavedRemoteDataSource {
  Future<ToggleTertarikResult> toggleTertarik({
    required String agendaId,
    required String deviceId,
  });

  Future<Map<String, int>> fetchTertarikCounts();

  Future<List<Agenda>> fetchAgendasByIds(List<String> ids);
}

/// Implementasi Supabase via RPC (`toggle_tertarik`, `get_tertarik_counts`) dan baca publik `agenda`.
class SupabaseSavedRemoteDataSource implements SavedRemoteDataSource {
  SupabaseSavedRemoteDataSource({this.client});

  final SupabaseClient? client;

  @override
  Future<ToggleTertarikResult> toggleTertarik({
    required String agendaId,
    required String deviceId,
  }) async {
    final supabase = client ?? SupabaseService.client;
    final response = await supabase.rpc<dynamic>(
      'toggle_tertarik',
      params: <String, dynamic>{
        'p_agenda_id': agendaId,
        'p_device_id': deviceId,
      },
    );

    final map = (response as Map).cast<String, dynamic>();
    final tertarik = map['tertarik'] == true;
    final total = (map['total'] as num?)?.toInt() ?? 0;
    return ToggleTertarikResult(tertarik: tertarik, total: total);
  }

  @override
  Future<Map<String, int>> fetchTertarikCounts() async {
    final supabase = client ?? SupabaseService.client;
    final response = await supabase.rpc<dynamic>('get_tertarik_counts');

    final rows = (response as List<dynamic>).cast<Map<String, dynamic>>();
    final counts = <String, int>{};
    for (final row in rows) {
      final agendaId = (row['agenda_id'] as String?) ?? '';
      if (agendaId.isEmpty) continue;
      counts[agendaId] = (row['total'] as num?)?.toInt() ?? 0;
    }
    return counts;
  }

  @override
  Future<List<Agenda>> fetchAgendasByIds(List<String> ids) async {
    if (ids.isEmpty) return const <Agenda>[];
    final supabase = client ?? SupabaseService.client;
    final response = await supabase
        .from('agenda')
        .select(
          'id, ormawa_id, judul, deskripsi, mulai, selesai, lokasi, lat, lng, poster_url, updated_at, ormawa(nama)',
        )
        .inFilter('id', ids);

    final rows = (response as List<dynamic>).cast<Map<String, dynamic>>();
    return rows.map(Agenda.fromMap).toList();
  }
}

/// Kontrak repositori untuk fitur `Tertarik` & `Agenda Saya` (`Screen -> Provider -> Repository`).
abstract class SavedRepository {
  Future<String> getOrCreateDeviceId();
  Future<List<Agenda>> readSavedAgendas();
  Future<Map<String, int>> fetchTertarikCounts();
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda);
  Future<SavedSyncResult> syncSavedAgendas();
}

/// Repositori utama `Tertarik` dan `Agenda Saya`.
class SupabaseSavedRepository implements SavedRepository {
  SupabaseSavedRepository({
    SavedRemoteDataSource? remoteDataSource,
    SavedLocalStore? localStore,
    SavedPosterStorage? posterStorage,
  })  : _remote = remoteDataSource ?? SupabaseSavedRemoteDataSource(),
        _local = localStore ?? SqliteSavedLocalStore(),
        _posterStorage = posterStorage ?? LocalSavedPosterStorage();

  final SavedRemoteDataSource _remote;
  final SavedLocalStore _local;
  final SavedPosterStorage _posterStorage;

  @override
  Future<String> getOrCreateDeviceId() => _local.getOrCreateDeviceId();

  @override
  Future<List<Agenda>> readSavedAgendas() => _local.readSavedAgendas();

  @override
  Future<Map<String, int>> fetchTertarikCounts() async {
    try {
      return await _remote.fetchTertarikCounts();
    } on SocketException {
      throw const SavedFailure(
        'Gagal memuat jumlah tertarik. Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const SavedFailure('Koneksi habis waktu saat memuat jumlah tertarik.');
    } on PostgrestException catch (error) {
      throw SavedFailure(
        error.message.trim().isEmpty
            ? 'Gagal memuat jumlah tertarik.'
            : error.message,
      );
    } catch (_) {
      throw const SavedFailure('Gagal memuat jumlah tertarik.');
    }
  }

  @override
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda) async {
    try {
      final deviceId = await _local.getOrCreateDeviceId();
      final result = await _remote.toggleTertarik(
        agendaId: agenda.id,
        deviceId: deviceId,
      );

      if (result.tertarik) {
        final savedPosterPath = await _posterStorage.savePosterForAgenda(agenda);
        final agendaToSave = savedPosterPath != null
            ? agenda.copyWith(posterLocalPath: savedPosterPath)
            : agenda;
        await _local.upsertSavedAgenda(agendaToSave);
      } else {
        await _local.deleteSavedAgenda(agenda.id);
        await _posterStorage.deletePoster(
          agendaId: agenda.id,
          localPath: agenda.posterLocalPath,
        );
      }

      return result;
    } on SocketException {
      throw const SavedFailure(
        'Butuh koneksi internet untuk mengubah status Tertarik.',
      );
    } on TimeoutException {
      throw const SavedFailure(
        'Koneksi habis waktu. Coba lagi saat internet stabil.',
      );
    } on PostgrestException catch (error) {
      throw SavedFailure(
        error.message.trim().isEmpty
            ? 'Gagal mengubah status Tertarik.'
            : error.message,
      );
    } on SavedFailure {
      rethrow;
    } catch (_) {
      throw const SavedFailure('Gagal mengubah status Tertarik.');
    }
  }

  @override
  Future<SavedSyncResult> syncSavedAgendas() async {
    final localSaved = await _local.readSavedAgendas();
    if (localSaved.isEmpty) {
      return const SavedSyncResult(
        savedAgendas: <Agenda>[],
        updatedAgendas: <Agenda>[],
        removedAgendaIds: <String>[],
        syncedFromServer: true,
      );
    }

    final List<Agenda> remoteItems;
    try {
      remoteItems = await _remote.fetchAgendasByIds(
        localSaved.map((e) => e.id).toList(),
      );
    } catch (_) {
      // Kueri server gagal (offline/error): jangan hapus data lokal apa pun.
      return SavedSyncResult(
        savedAgendas: localSaved,
        updatedAgendas: const <Agenda>[],
        removedAgendaIds: const <String>[],
        syncedFromServer: false,
      );
    }

    final remoteById = <String, Agenda>{
      for (final item in remoteItems) item.id: item,
    };

    final updatedAgendas = <Agenda>[];
    final removedIds = <String>[];

    for (final localItem in localSaved) {
      final remoteItem = remoteById[localItem.id];
      if (remoteItem == null) {
        await _local.deleteSavedAgenda(localItem.id);
        await _posterStorage.deletePoster(
          agendaId: localItem.id,
          localPath: localItem.posterLocalPath,
        );
        removedIds.add(localItem.id);
        continue;
      }

      final hasChanged = _hasAgendaChanged(localItem, remoteItem);
      if (hasChanged || localItem.posterLocalPath == null) {
        String? posterPath = localItem.posterLocalPath;
        if (localItem.posterUrl != remoteItem.posterUrl || posterPath == null) {
          posterPath = await _posterStorage.savePosterForAgenda(remoteItem);
        }
        final updated = posterPath != null
            ? remoteItem.copyWith(posterLocalPath: posterPath)
            : remoteItem;
        await _local.upsertSavedAgenda(updated);
        if (hasChanged) {
          updatedAgendas.add(updated);
        }
      }
    }

    final latest = await _local.readSavedAgendas();
    return SavedSyncResult(
      savedAgendas: latest,
      updatedAgendas: updatedAgendas,
      removedAgendaIds: removedIds,
      syncedFromServer: true,
    );
  }

  static bool _hasAgendaChanged(Agenda localItem, Agenda remoteItem) {
    return localItem.judul != remoteItem.judul ||
        localItem.deskripsi != remoteItem.deskripsi ||
        !localItem.mulai.toUtc().isAtSameMomentAs(remoteItem.mulai.toUtc()) ||
        !localItem.selesai.toUtc().isAtSameMomentAs(remoteItem.selesai.toUtc()) ||
        localItem.lokasi != remoteItem.lokasi ||
        localItem.lat != remoteItem.lat ||
        localItem.lng != remoteItem.lng ||
        localItem.posterUrl != remoteItem.posterUrl ||
        localItem.ormawaNama != remoteItem.ormawaNama ||
        !localItem.updatedAt.toUtc().isAtSameMomentAs(
              remoteItem.updatedAt.toUtc(),
            );
  }
}
