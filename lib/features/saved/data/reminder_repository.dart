import '../../../core/services/local_notification_service.dart';
import '../../../core/services/wita_reminder_helper.dart';
import '../../agenda/data/agenda.dart';
import 'saved_local_store.dart';
import 'saved_repository.dart';

/// Kontrak repositori pengingat lokal berbasis `saved_agenda` dan `app_prefs`.
abstract class ReminderRepository {
  Future<bool> isReminderEnabled();
  Future<void> setReminderEnabled(bool enabled, {DateTime? now});
  Future<void> scheduleForAgenda(Agenda agenda, {DateTime? now});
  Future<void> cancelForAgenda(String agendaId);
  Future<void> rescheduleAll({DateTime? now});
  Future<void> syncReminders(SavedSyncResult syncResult, {DateTime? now});
}

/// Implementasi penjadwalan/pembatalan pengingat lokal WITA (`Screen -> Provider -> Repository`).
class LocalReminderRepository implements ReminderRepository {
  LocalReminderRepository({
    SavedLocalStore? localStore,
    LocalNotificationService? notificationService,
  })  : _local = localStore ?? SqliteSavedLocalStore(),
        _notifications =
            notificationService ?? FlutterLocalNotificationService();

  final SavedLocalStore _local;
  final LocalNotificationService _notifications;

  @override
  Future<bool> isReminderEnabled() => _local.getReminderEnabled();

  @override
  Future<void> setReminderEnabled(bool enabled, {DateTime? now}) async {
    await _local.setReminderEnabled(enabled);
    if (!enabled) {
      await _notifications.cancelAll();
      return;
    }
    await rescheduleAll(now: now);
  }

  @override
  Future<void> scheduleForAgenda(Agenda agenda, {DateTime? now}) async {
    final enabled = await _local.getReminderEnabled();
    if (!enabled) return;

    // Batalkan dulu ID yang sama agar jadwal selalu bersih dan tidak dobel.
    await cancelForAgenda(agenda.id);

    final specs = WitaReminderHelper.buildReminders(
      agenda: agenda,
      now: now ?? DateTime.now(),
    );
    for (final spec in specs) {
      await _notifications.scheduleInexact(
        id: spec.notificationId,
        title: spec.title,
        body: spec.body,
        scheduledAt: spec.scheduledAt,
      );
    }
  }

  @override
  Future<void> cancelForAgenda(String agendaId) async {
    for (final id in WitaReminderHelper.allNotificationIdsFor(agendaId)) {
      await _notifications.cancel(id);
    }
  }

  @override
  Future<void> rescheduleAll({DateTime? now}) async {
    final enabled = await _local.getReminderEnabled();
    if (!enabled) {
      await _notifications.cancelAll();
      return;
    }

    final savedAgendas = await _local.readSavedAgendas();
    final referenceNow = now ?? DateTime.now();
    for (final agenda in savedAgendas) {
      await scheduleForAgenda(agenda, now: referenceNow);
    }
  }

  @override
  Future<void> syncReminders(
    SavedSyncResult syncResult, {
    DateTime? now,
  }) async {
    // Jika sinkron gagal atau offline, jangan batalkan atau hapus pengingat apa pun.
    if (!syncResult.syncedFromServer) return;

    for (final removedId in syncResult.removedAgendaIds) {
      await cancelForAgenda(removedId);
    }

    final enabled = await _local.getReminderEnabled();
    if (!enabled) return;

    final referenceNow = now ?? DateTime.now();
    for (final updatedAgenda in syncResult.updatedAgendas) {
      await scheduleForAgenda(updatedAgenda, now: referenceNow);
    }
  }
}
