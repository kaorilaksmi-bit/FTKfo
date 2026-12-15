import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/ormawa/form/agenda_draft.dart';
import 'package:ftkfo/features/ormawa/form/agenda_draft_store.dart';
import 'package:ftkfo/features/ormawa/form/ormawa_agenda_form_provider.dart';
import 'package:ftkfo/features/ormawa/form/ormawa_agenda_form_repository.dart';

class _InMemoryDraftStore implements AgendaDraftStore {
  AgendaDraft? current;

  @override
  Future<void> clearDraft() async {
    current = null;
  }

  @override
  Future<AgendaDraft?> loadDraft() async => current;

  @override
  Future<void> saveDraft(AgendaDraft draft) async {
    current = draft;
  }
}

class _FakeFormRepository implements OrmawaAgendaFormRepository {
  _FakeFormRepository({this.error});

  final Object? error;
  DateTime? lastMulaiUtc;
  DateTime? lastSelesaiUtc;

  String? deletedOldPosterUrl;

  @override
  Future<String> uploadPoster({
    required Uint8List bytes,
    required String extension,
  }) async {
    if (error != null) throw error!;
    return 'https://example.com/poster/new.jpg';
  }

  @override
  Future<void> deletePosterByUrl(String posterUrl) async {
    deletedOldPosterUrl = posterUrl;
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
    if (error != null) throw error!;
    lastMulaiUtc = mulaiUtc;
    lastSelesaiUtc = selesaiUtc;
    return Agenda(
      id: 'new-1',
      ormawaId: 'ormawa-1',
      judul: judul,
      deskripsi: deskripsi,
      mulai: mulaiUtc,
      selesai: selesaiUtc,
      lokasi: lokasi,
      updatedAt: DateTime.utc(2026, 12, 15),
    );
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
    if (error != null) throw error!;
    lastMulaiUtc = mulaiUtc;
    lastSelesaiUtc = selesaiUtc;
    return Agenda(
      id: agendaId,
      ormawaId: 'ormawa-1',
      judul: judul,
      deskripsi: deskripsi,
      mulai: mulaiUtc,
      selesai: selesaiUtc,
      lokasi: lokasi,
      updatedAt: DateTime.utc(2026, 12, 15),
    );
  }
}

void main() {
  group('OrmawaAgendaFormProvider', () {
    test('menolak jika isian wajib kosong atau jam selesai < jam mulai',
        () async {
      final provider = OrmawaAgendaFormProvider(
        _FakeFormRepository(),
        _InMemoryDraftStore(),
      );

      final emptyTitle = await provider.submit(
        judul: '  ',
        deskripsi: '',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 9, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 0),
        lokasi: 'Aula FTK',
      );
      expect(emptyTitle, isFalse);
      expect(provider.errorMessage, 'Judul agenda wajib diisi.');

      final invalidTime = await provider.submit(
        judul: 'Seminar',
        deskripsi: '',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 13, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 0),
        lokasi: 'Aula FTK',
      );
      expect(invalidTime, isFalse);
      expect(
        provider.errorMessage,
        'Jam selesai harus sama atau setelah jam mulai.',
      );
    });

    test('simpan berhasil mengonversi WITA ke UTC dan menghapus draft',
        () async {
      final repo = _FakeFormRepository();
      final draftStore = _InMemoryDraftStore();
      final provider = OrmawaAgendaFormProvider(repo, draftStore);

      await provider.saveDraft(
        judul: 'Draft Seminar',
        deskripsi: 'Ket',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 9, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 0),
        lokasi: 'Aula FTK',
      );
      expect(draftStore.current, isNotNull);

      final ok = await provider.submit(
        judul: 'Seminar AI',
        deskripsi: 'Terbuka untuk umum',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 9, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 30),
        lokasi: 'Aula FTK',
      );

      expect(ok, isTrue);
      expect(draftStore.current, isNull);
      expect(repo.lastMulaiUtc, DateTime.utc(2026, 12, 20, 1, 0));
      expect(repo.lastSelesaiUtc, DateTime.utc(2026, 12, 20, 3, 30));
    });

    test('simpan gagal tidak menghapus draft dan menampilkan pesan error',
        () async {
      final repo = _FakeFormRepository(
        error: const OrmawaAgendaFormFailure('Akses ditolak'),
      );
      final draftStore = _InMemoryDraftStore();
      final provider = OrmawaAgendaFormProvider(repo, draftStore);

      await provider.saveDraft(
        judul: 'Draft Seminar',
        deskripsi: '',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 9, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 0),
        lokasi: 'Aula FTK',
      );

      final ok = await provider.submit(
        agendaId: 'a1',
        judul: 'Seminar AI',
        deskripsi: '',
        tanggal: DateTime(2026, 12, 20),
        jamMulai: const TimeOfDay(hour: 9, minute: 0),
        jamSelesai: const TimeOfDay(hour: 11, minute: 0),
        lokasi: 'Aula FTK',
      );

      expect(ok, isFalse);
      expect(provider.errorMessage, 'Akses ditolak');
      expect(draftStore.current, isNotNull);
    });
  });
}
