import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_wita_helper.dart';

Agenda _makeAgenda({
  required String id,
  required DateTime mulai,
  required DateTime selesai,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    ormawaNama: 'HMJ TI',
    judul: 'Agenda $id',
    deskripsi: '',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'Aula FTK',
    updatedAt: mulai,
  );
}

void main() {
  group('AgendaWitaHelper', () {
    test('toWitaDay shifts UTC across midnight to WITA date', () {
      // 2026-12-14 17:00 UTC == 2026-12-15 01:00 WITA
      final utcTime = DateTime.utc(2026, 12, 14, 17, 0);
      final witaDay = AgendaWitaHelper.toWitaDay(utcTime);
      expect(witaDay, DateTime(2026, 12, 15));
    });

    test('activeAgendas excludes Selesai and sorts nearest start first', () {
      final now = DateTime.utc(2026, 12, 15, 4, 0); // 12:00 WITA
      final selesaiAgenda = _makeAgenda(
        id: 'done',
        mulai: DateTime.utc(2026, 12, 15, 1, 0),
        selesai: DateTime.utc(2026, 12, 15, 3, 0), // 11:00 WITA (lewat)
      );
      final laterActive = _makeAgenda(
        id: 'later',
        mulai: DateTime.utc(2026, 12, 16, 2, 0),
        selesai: DateTime.utc(2026, 12, 16, 4, 0),
      );
      final soonerActive = _makeAgenda(
        id: 'sooner',
        mulai: DateTime.utc(2026, 12, 15, 5, 0),
        selesai: DateTime.utc(2026, 12, 15, 7, 0),
      );

      final result = AgendaWitaHelper.activeAgendas(
        [laterActive, selesaiAgenda, soonerActive],
        now,
      );

      expect(result.map((a) => a.id), ['sooner', 'later']);
    });

    test('agendasOnWitaDate includes both active and Selesai on matching day',
        () {
      final targetDay = DateTime(2026, 12, 15);
      final onDay = _makeAgenda(
        id: 'on-day',
        mulai: DateTime.utc(2026, 12, 14, 23, 0), // 15 Des 07:00 WITA
        selesai: DateTime.utc(2026, 12, 15, 1, 0), // 15 Des 09:00 WITA
      );
      final otherDay = _makeAgenda(
        id: 'other-day',
        mulai: DateTime.utc(2026, 12, 16, 1, 0),
        selesai: DateTime.utc(2026, 12, 16, 3, 0),
      );

      final result = AgendaWitaHelper.agendasOnWitaDate(
        [onDay, otherDay],
        targetDay,
      );

      expect(result.map((a) => a.id), ['on-day']);
    });

    test('formatTimeRange and formatDateShort display WITA', () {
      final agenda = _makeAgenda(
        id: 'a1',
        mulai: DateTime.utc(2026, 12, 15, 1, 0), // 09:00 WITA
        selesai: DateTime.utc(2026, 12, 15, 4, 30), // 12:30 WITA
      );

      expect(AgendaWitaHelper.formatTimeRange(agenda), '09:00 - 12:30 WITA');
      expect(
        AgendaWitaHelper.formatDateShort(agenda.mulai),
        'Selasa, 15 Des 2026',
      );
    });
  });
}
