import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/agenda/data/agenda.dart';

/// Jenis pengingat lokal untuk setiap agenda yang ditandai `Tertarik`.
enum ReminderKind {
  hMinus1,
  oneHourBefore,
}

/// Spesifikasi satu notifikasi pengingat terjadwal pada zona waktu WITA.
class ScheduledReminderSpec {
  const ScheduledReminderSpec({
    required this.notificationId,
    required this.kind,
    required this.scheduledAt,
    required this.title,
    required this.body,
  });

  final int notificationId;
  final ReminderKind kind;
  final tz.TZDateTime scheduledAt;
  final String title;
  final String body;
}

/// Helper perhitungan waktu pengingat zona WITA (`Asia/Makassar`) dan ID notifikasi tetap.
class WitaReminderHelper {
  WitaReminderHelper._();

  static const String witaZoneName = 'Asia/Makassar';
  static bool _initialized = false;

  /// Menginisialisasi basis data zona waktu `timezone` satu kali.
  static void ensureTimeZonesInitialized() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Lokasi zona waktu WITA (`Asia/Makassar`).
  static tz.Location get witaLocation {
    ensureTimeZonesInitialized();
    return tz.getLocation(witaZoneName);
  }

  /// Menghasilkan ID notifikasi integer positif yang stabil untuk pasangan [agendaId] dan [kind].
  static int notificationIdFor(String agendaId, ReminderKind kind) {
    final input = '${agendaId.trim()}::${kind.name}';
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  /// Mengembalikan kedua ID notifikasi milik [agendaId] (`H-1` dan `1 jam sebelum`).
  static List<int> allNotificationIdsFor(String agendaId) {
    return <int>[
      notificationIdFor(agendaId, ReminderKind.hMinus1),
      notificationIdFor(agendaId, ReminderKind.oneHourBefore),
    ];
  }

  /// Menghitung jadwal pengingat WITA yang belum lewat terhadap [now] (melewati waktu lewat tanpa error).
  static List<ScheduledReminderSpec> buildReminders({
    required Agenda agenda,
    required DateTime now,
  }) {
    final loc = witaLocation;
    final startWita = tz.TZDateTime.from(agenda.mulai.toUtc(), loc);
    final nowWita = tz.TZDateTime.from(now.toUtc(), loc);

    final timeLabel =
        '${startWita.hour.toString().padLeft(2, '0')}.${startWita.minute.toString().padLeft(2, '0')} WITA';

    final specs = <ScheduledReminderSpec>[];

    final prevDay = startWita.subtract(const Duration(days: 1));
    final hMinus1At19 = tz.TZDateTime(
      loc,
      prevDay.year,
      prevDay.month,
      prevDay.day,
      19,
      0,
    );
    if (hMinus1At19.isAfter(nowWita)) {
      specs.add(
        ScheduledReminderSpec(
          notificationId: notificationIdFor(agenda.id, ReminderKind.hMinus1),
          kind: ReminderKind.hMinus1,
          scheduledAt: hMinus1At19,
          title: 'Pengingat Agenda Besok',
          body: '${agenda.judul} · $timeLabel di ${agenda.lokasi}',
        ),
      );
    }

    final oneHourBefore = startWita.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(nowWita)) {
      specs.add(
        ScheduledReminderSpec(
          notificationId:
              notificationIdFor(agenda.id, ReminderKind.oneHourBefore),
          kind: ReminderKind.oneHourBefore,
          scheduledAt: oneHourBefore,
          title: '1 Jam Lagi: ${agenda.judul}',
          body: 'Mulai $timeLabel di ${agenda.lokasi}',
        ),
      );
    }

    return specs;
  }
}
