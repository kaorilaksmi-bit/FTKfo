import '../data/agenda.dart';

/// Helper pemformatan dan pengelompokan jadwal agenda pada zona waktu WITA (`UTC+8`).
class AgendaWitaHelper {
  AgendaWitaHelper._();

  static const List<String> _dayNames = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _monthShortNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _monthFullNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Mengembalikan tanggal kalender WITA (`year, month, day`) dari [dateTime].
  static DateTime toWitaDay(DateTime dateTime) {
    final wita = dateTime.toUtc().add(Agenda.witaOffset);
    return DateTime(wita.year, wita.month, wita.day);
  }

  /// Mengembalikan `true` jika [a] dan [b] jatuh pada tanggal WITA yang sama.
  static bool isSameWitaDay(DateTime a, DateTime b) {
    final dayA = toWitaDay(a);
    final dayB = toWitaDay(b);
    return dayA.year == dayB.year &&
        dayA.month == dayB.month &&
        dayA.day == dayB.day;
  }

  /// Mengambil agenda yang masih aktif (belum lewat jam selesai WITA), terurut terdekat.
  static List<Agenda> activeAgendas(List<Agenda> agendas, DateTime now) {
    final active = agendas.where((item) => !item.isSelesaiAt(now)).toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));
    return active;
  }

  /// Mengambil agenda pada tanggal WITA [selectedWitaDay] (termasuk yang `Selesai`).
  static List<Agenda> agendasOnWitaDate(
    List<Agenda> agendas,
    DateTime selectedWitaDay,
  ) {
    final filtered = agendas
        .where(
          (item) => _matchesCalendarDay(item.mulai, selectedWitaDay),
        )
        .toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));
    return filtered;
  }

  static bool _matchesCalendarDay(DateTime agendaStart, DateTime calendarDay) {
    final witaStart = toWitaDay(agendaStart);
    return witaStart.year == calendarDay.year &&
        witaStart.month == calendarDay.month &&
        witaStart.day == calendarDay.day;
  }

  /// Format tanggal WITA ringkas, mis. `Selasa, 15 Des 2026`.
  static String formatDateShort(DateTime dateTime) {
    final wita = dateTime.toUtc().add(Agenda.witaOffset);
    final day = _dayNames[wita.weekday - 1];
    final month = _monthShortNames[wita.month - 1];
    return '$day, ${wita.day} $month ${wita.year}';
  }

  /// Format tanggal WITA lengkap, mis. `Sabtu, 19 Desember 2026`.
  static String formatDateFull(DateTime dateTime) {
    final wita = dateTime.toUtc().add(Agenda.witaOffset);
    final day = _dayNames[wita.weekday - 1];
    final month = _monthFullNames[wita.month - 1];
    return '$day, ${wita.day} $month ${wita.year}';
  }

  /// Format rentang jam WITA, mis. `09:00 - 12:00 WITA`.
  static String formatTimeRange(Agenda agenda) {
    final start = agenda.mulaiWita;
    final end = agenda.selesaiWita;
    return '${_twoDigits(start.hour)}:${_twoDigits(start.minute)} - '
        '${_twoDigits(end.hour)}:${_twoDigits(end.minute)} WITA';
  }

  /// Format rentang jam WITA dengan pemisah titik, mis. `09.00 – 12.00 WITA`.
  static String formatTimeRangeDot(Agenda agenda) {
    final start = agenda.mulaiWita;
    final end = agenda.selesaiWita;
    return '${_twoDigits(start.hour)}.${_twoDigits(start.minute)} – '
        '${_twoDigits(end.hour)}.${_twoDigits(end.minute)} WITA';
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
