import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_filter.dart';

Agenda _agenda({
  required String id,
  required String judul,
  required String ormawaNama,
  required DateTime mulai,
  required DateTime selesai,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-$ormawaNama',
    ormawaNama: ormawaNama,
    judul: judul,
    deskripsi: '',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'FTK',
    updatedAt: mulai,
  );
}

void main() {
  // Selasa, 15 Des 2026 12:00 WITA (04:00 UTC)
  // Minggu WITA: Senin 14 Des 2026 s/d Minggu 20 Des 2026
  final now = DateTime.utc(2026, 12, 15, 4, 0);

  final selesaiAgenda = _agenda(
    id: 'done',
    judul: 'Workshop Flutter Lama',
    ormawaNama: 'HMJ TI',
    mulai: DateTime.utc(2026, 12, 15, 0, 0),
    selesai: DateTime.utc(2026, 12, 15, 2, 0), // 10:00 WITA (lewat)
  );
  final thisWeekTi = _agenda(
    id: 'week-ti',
    judul: 'SEMINAR Flutter',
    ormawaNama: 'HMJ TI',
    mulai: DateTime.utc(2026, 12, 18, 2, 0), // Jumat 18 Des 10:00 WITA
    selesai: DateTime.utc(2026, 12, 18, 4, 0),
  );
  final sundayNightBem = _agenda(
    id: 'sun-bem',
    judul: 'Rapat Koordinasi BEM',
    ormawaNama: 'BEM FTK',
    // Minggu 20 Des 22:00 WITA (14:00 UTC) -> masih minggu ini
    mulai: DateTime.utc(2026, 12, 20, 14, 0),
    selesai: DateTime.utc(2026, 12, 20, 15, 0),
  );
  final nextWeekTi = _agenda(
    id: 'next-week',
    judul: 'Seminar AI',
    ormawaNama: 'HMJ TI',
    // Senin 21 Des 01:00 WITA (20 Des 17:00 UTC) -> minggu depan, masih bulan ini
    mulai: DateTime.utc(2026, 12, 20, 17, 0),
    selesai: DateTime.utc(2026, 12, 20, 19, 0),
  );
  final nextMonthPokja = _agenda(
    id: 'next-month',
    judul: 'Seminar Tahun Baru',
    ormawaNama: 'POKJA',
    mulai: DateTime.utc(2027, 1, 5, 1, 0),
    selesai: DateTime.utc(2027, 1, 5, 3, 0),
  );

  final all = [
    nextMonthPokja,
    nextWeekTi,
    selesaiAgenda,
    sundayNightBem,
    thisWeekTi,
  ];

  group('AgendaFilter', () {
    test('excludes Selesai agendas and sorts active results nearest first', () {
      final result = AgendaFilter.apply(
        agendas: all,
        query: '',
        selectedOrmawa: null,
        dateFilter: AgendaDateFilterType.semua,
        now: now,
      );

      expect(
        result.map((a) => a.id),
        ['week-ti', 'sun-bem', 'next-week', 'next-month'],
      );
    });

    test('filters title case-insensitively and combines with ormawa using AND',
        () {
      final result = AgendaFilter.apply(
        agendas: all,
        query: 'seminar',
        selectedOrmawa: 'HMJ TI',
        dateFilter: AgendaDateFilterType.semua,
        now: now,
      );

      expect(result.map((a) => a.id), ['week-ti', 'next-week']);
    });

    test('mingguIni uses Monday-Sunday bounds in WITA', () {
      final result = AgendaFilter.apply(
        agendas: all,
        query: '',
        selectedOrmawa: null,
        dateFilter: AgendaDateFilterType.mingguIni,
        now: now,
      );

      expect(result.map((a) => a.id), ['week-ti', 'sun-bem']);
    });

    test('bulanIni matches WITA month and year', () {
      final result = AgendaFilter.apply(
        agendas: all,
        query: '',
        selectedOrmawa: null,
        dateFilter: AgendaDateFilterType.bulanIni,
        now: now,
      );

      expect(result.map((a) => a.id), ['week-ti', 'sun-bem', 'next-week']);
    });

    test('pilihTanggal matches single WITA date', () {
      final result = AgendaFilter.apply(
        agendas: all,
        query: '',
        selectedOrmawa: null,
        dateFilter: AgendaDateFilterType.pilihTanggal,
        selectedWitaDate: DateTime(2026, 12, 21),
        now: now,
      );

      expect(result.map((a) => a.id), ['next-week']);
    });

    test('availableOrmawaOptions includes 5 FTK ormawa without duplicates', () {
      final options = AgendaFilter.availableOrmawaOptions(all);
      expect(
        options,
        ['BEM FTK', 'HMJ TI', 'HMJ TEK-IN', 'Study Club', 'POKJA'],
      );
    });
  });
}
