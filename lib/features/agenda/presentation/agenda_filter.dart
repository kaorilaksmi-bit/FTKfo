import '../data/agenda.dart';
import 'agenda_wita_helper.dart';

/// Pilihan rentang tanggal cepat pada layar Cari dan Filter Agenda.
enum AgendaDateFilterType {
  semua,
  mingguIni,
  bulanIni,
  pilihTanggal,
}

/// Logika murni penyaringan agenda berdasarkan kata kunci, ormawa, dan tanggal WITA.
class AgendaFilter {
  AgendaFilter._();

  /// Daftar 5 ormawa FTK Undiksha sebagai fallback bila data agenda belum lengkap.
  static const List<String> defaultOrmawaNames = <String>[
    'BEM FTK',
    'HMJ TI',
    'HMJ TEK-IN',
    'Study Club',
    'POKJA',
  ];

  /// Mengambil daftar ormawa dari data agenda yang tersedia, dilengkapi 5 ormawa baku.
  static List<String> availableOrmawaOptions(List<Agenda> agendas) {
    final seen = <String>{};
    final result = <String>[];

    for (final name in defaultOrmawaNames) {
      if (seen.add(name)) {
        result.add(name);
      }
    }

    for (final agenda in agendas) {
      final name = agenda.ormawaNama?.trim();
      if (name != null && name.isNotEmpty && seen.add(name)) {
        result.add(name);
      }
    }

    return result;
  }

  /// Menyaring [agendas] dengan logika DAN (kata kunci judul, ormawa, tanggal WITA).
  /// Agenda berstatus `Selesai` (jam selesai WITA lewat terhadap [now]) tidak ditampilkan.
  static List<Agenda> apply({
    required List<Agenda> agendas,
    required String query,
    required String? selectedOrmawa,
    required AgendaDateFilterType dateFilter,
    DateTime? selectedWitaDate,
    required DateTime now,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final normalizedOrmawa = selectedOrmawa?.trim().toLowerCase();
    final nowWitaDay = AgendaWitaHelper.toWitaDay(now);

    final startOfWeek = nowWitaDay.subtract(
      Duration(days: nowWitaDay.weekday - DateTime.monday),
    );
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final filtered = agendas.where((agenda) {
      if (agenda.isSelesaiAt(now)) {
        return false;
      }

      if (normalizedQuery.isNotEmpty &&
          !agenda.judul.toLowerCase().contains(normalizedQuery)) {
        return false;
      }

      if (normalizedOrmawa != null && normalizedOrmawa.isNotEmpty) {
        final agendaOrmawa = (agenda.ormawaNama ?? '').trim().toLowerCase();
        if (agendaOrmawa != normalizedOrmawa) {
          return false;
        }
      }

      final agendaWitaDay = AgendaWitaHelper.toWitaDay(agenda.mulai);
      switch (dateFilter) {
        case AgendaDateFilterType.semua:
          return true;
        case AgendaDateFilterType.mingguIni:
          return !agendaWitaDay.isBefore(startOfWeek) &&
              !agendaWitaDay.isAfter(endOfWeek);
        case AgendaDateFilterType.bulanIni:
          return agendaWitaDay.year == nowWitaDay.year &&
              agendaWitaDay.month == nowWitaDay.month;
        case AgendaDateFilterType.pilihTanggal:
          if (selectedWitaDate == null) return true;
          return agendaWitaDay.year == selectedWitaDate.year &&
              agendaWitaDay.month == selectedWitaDate.month &&
              agendaWitaDay.day == selectedWitaDate.day;
      }
    }).toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));

    return filtered;
  }
}
