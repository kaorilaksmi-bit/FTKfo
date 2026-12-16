import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/services/wita_reminder_helper.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';

Agenda _agendaStartingAtWita({
  required String id,
  required int year,
  required int month,
  required int day,
  required int hour,
  int minute = 0,
}) {
  // Konversi jam dinding WITA (UTC+8) ke UTC.
  final startUtc = DateTime.utc(year, month, day, hour, minute)
      .subtract(Agenda.witaOffset);
  return Agenda(
    id: id,
    ormawaId: 'o1',
    ormawaNama: 'HMJ TI',
    judul: 'Pelatihan $id',
    deskripsi: 'Deskripsi',
    mulai: startUtc,
    selesai: startUtc.add(const Duration(hours: 2)),
    lokasi: 'Aula FTK',
    updatedAt: startUtc,
  );
}

void main() {
  group('WitaReminderHelper', () {
    test('computes H-1 19.00 WITA and 1 hour before start in Asia/Makassar', () {
      // Agenda: 20 Des 2026 jam 09.00 WITA.
      final agenda = _agendaStartingAtWita(
        id: 'agenda-1',
        year: 2026,
        month: 12,
        day: 20,
        hour: 9,
      );
      // Sekarang: 18 Des 2026 jam 10.00 WITA.
      final nowUtc = DateTime.utc(2026, 12, 18, 2, 0);

      final specs = WitaReminderHelper.buildReminders(
        agenda: agenda,
        now: nowUtc,
      );

      expect(specs.length, 2);

      final hMinus1 = specs[0];
      expect(hMinus1.kind, ReminderKind.hMinus1);
      expect(hMinus1.scheduledAt.location.name, 'Asia/Makassar');
      expect(hMinus1.scheduledAt.year, 2026);
      expect(hMinus1.scheduledAt.month, 12);
      expect(hMinus1.scheduledAt.day, 19);
      expect(hMinus1.scheduledAt.hour, 19);
      expect(hMinus1.scheduledAt.minute, 0);

      final oneHour = specs[1];
      expect(oneHour.kind, ReminderKind.oneHourBefore);
      expect(oneHour.scheduledAt.year, 2026);
      expect(oneHour.scheduledAt.month, 12);
      expect(oneHour.scheduledAt.day, 20);
      expect(oneHour.scheduledAt.hour, 8);
      expect(oneHour.scheduledAt.minute, 0);
    });

    test('skips past reminder times without throwing', () {
      // Agenda: 20 Des 2026 jam 09.00 WITA.
      final agenda = _agendaStartingAtWita(
        id: 'agenda-2',
        year: 2026,
        month: 12,
        day: 20,
        hour: 9,
      );

      // Sekarang: 19 Des 2026 jam 20.00 WITA (H-1 19.00 sudah lewat, 1 jam sebelum belum).
      final afterHMinus1Utc = DateTime.utc(2026, 12, 19, 12, 0);
      final onlyOneHour = WitaReminderHelper.buildReminders(
        agenda: agenda,
        now: afterHMinus1Utc,
      );
      expect(onlyOneHour.length, 1);
      expect(onlyOneHour.first.kind, ReminderKind.oneHourBefore);

      // Sekarang: 20 Des 2026 jam 08.30 WITA (< 1 jam lagi, keduanya lewat).
      final lessThanOneHourUtc = DateTime.utc(2026, 12, 20, 0, 30);
      final none = WitaReminderHelper.buildReminders(
        agenda: agenda,
        now: lessThanOneHourUtc,
      );
      expect(none, isEmpty);
    });

    test('produces deterministic notification IDs per agenda and kind', () {
      final id1a = WitaReminderHelper.notificationIdFor(
        'agenda-abc',
        ReminderKind.hMinus1,
      );
      final id1b = WitaReminderHelper.notificationIdFor(
        'agenda-abc',
        ReminderKind.hMinus1,
      );
      final id2 = WitaReminderHelper.notificationIdFor(
        'agenda-abc',
        ReminderKind.oneHourBefore,
      );

      expect(id1a, id1b);
      expect(id1a, isPositive);
      expect(id1a, isNot(id2));
    });
  });
}
