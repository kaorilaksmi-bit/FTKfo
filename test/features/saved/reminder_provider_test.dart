import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/services/local_notification_service.dart';
import 'package:ftkfo/core/services/wita_reminder_helper.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/saved/data/reminder_repository.dart';
import 'package:ftkfo/features/saved/data/saved_local_store.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';
import 'package:ftkfo/features/saved/presentation/reminder_provider.dart';
import 'package:timezone/timezone.dart' as tz;

class _InMemorySavedStore implements SavedLocalStore {
  bool reminderEnabled = true;
  final Map<String, Agenda> saved = <String, Agenda>{};

  @override
  Future<String> getOrCreateDeviceId() async => 'dev-1';

  @override
  Future<bool> getReminderEnabled() async => reminderEnabled;

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    reminderEnabled = enabled;
  }

  @override
  Future<List<Agenda>> readSavedAgendas() async => saved.values.toList();

  @override
  Future<void> upsertSavedAgenda(Agenda agenda) async {
    saved[agenda.id] = agenda;
  }

  @override
  Future<void> deleteSavedAgenda(String agendaId) async {
    saved.remove(agendaId);
  }
}

class _FakeNotificationService implements LocalNotificationService {
  final Map<int, tz.TZDateTime> scheduled = <int, tz.TZDateTime>{};
  final List<int> cancelledIds = <int>[];
  int cancelAllCalls = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleInexact({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledAt,
  }) async {
    scheduled[id] = scheduledAt;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    cancelAllCalls++;
  }
}

Agenda _agenda(String id, DateTime startUtc) {
  return Agenda(
    id: id,
    ormawaId: 'o1',
    ormawaNama: 'HMJ TI',
    judul: 'Agenda $id',
    deskripsi: 'Desc',
    mulai: startUtc,
    selesai: startUtc.add(const Duration(hours: 2)),
    lokasi: 'Aula FTK',
    updatedAt: startUtc,
  );
}

void main() {
  group('ReminderProvider & LocalReminderRepository', () {
    test('schedules on Tertarik and cancels both reminders when removed',
        () async {
      final store = _InMemorySavedStore();
      final notif = _FakeNotificationService();
      final nowUtc = DateTime.utc(2026, 12, 18, 2, 0);
      final repo = LocalReminderRepository(
        localStore: store,
        notificationService: notif,
      );
      final provider = ReminderProvider(repo, nowProvider: () => nowUtc);

      final agenda = _agenda(
        'a1',
        DateTime.utc(2026, 12, 20, 1, 0), // 20 Des 09.00 WITA
      );

      await provider.handleSavedToggled(agenda, true);
      expect(notif.scheduled.length, 2);

      await provider.handleSavedToggled(agenda, false);
      expect(notif.scheduled, isEmpty);
      expect(
        notif.cancelledIds,
        containsAll(WitaReminderHelper.allNotificationIdsFor('a1')),
      );
    });

    test('toggle off cancels all and toggle on reschedules future reminders',
        () async {
      final store = _InMemorySavedStore();
      final notif = _FakeNotificationService();
      final nowUtc = DateTime.utc(2026, 12, 18, 2, 0);
      final repo = LocalReminderRepository(
        localStore: store,
        notificationService: notif,
      );
      final provider = ReminderProvider(repo, nowProvider: () => nowUtc);

      final futureAgenda = _agenda('a-future', DateTime.utc(2026, 12, 20, 1, 0));
      final pastAgenda = _agenda('a-past', DateTime.utc(2026, 12, 10, 1, 0));
      await store.upsertSavedAgenda(futureAgenda);
      await store.upsertSavedAgenda(pastAgenda);

      await provider.setReminderEnabled(false);
      expect(provider.isEnabled, isFalse);
      expect(store.reminderEnabled, isFalse);
      expect(notif.cancelAllCalls, 1);
      expect(notif.scheduled, isEmpty);

      await provider.setReminderEnabled(true);
      expect(provider.isEnabled, isTrue);
      expect(store.reminderEnabled, isTrue);
      // Hanya futureAgenda (2 jadwal), pastAgenda dilewati tanpa error.
      expect(notif.scheduled.length, 2);
    });

    test('sync cancels deleted agenda, reschedules updated, and ignores failed sync',
        () async {
      final store = _InMemorySavedStore();
      final notif = _FakeNotificationService();
      final nowUtc = DateTime.utc(2026, 12, 18, 2, 0);
      final repo = LocalReminderRepository(
        localStore: store,
        notificationService: notif,
      );
      final provider = ReminderProvider(repo, nowProvider: () => nowUtc);

      final updatedAgenda = _agenda('a1', DateTime.utc(2026, 12, 22, 1, 0));
      final deletedId = 'a2';
      for (final id in WitaReminderHelper.allNotificationIdsFor(deletedId)) {
        notif.scheduled[id] = tz.TZDateTime.now(WitaReminderHelper.witaLocation);
      }

      // Gagal sinkron (offline): tidak membatalkan apa pun.
      await provider.handleSavedSynced(
        SavedSyncResult(
          savedAgendas: [updatedAgenda],
          updatedAgendas: const [],
          removedAgendaIds: [deletedId],
          syncedFromServer: false,
        ),
      );
      expect(notif.scheduled.length, 2);

      // Sinkron berhasil: a2 dibatalkan, a1 dijadwalkan ulang.
      await provider.handleSavedSynced(
        SavedSyncResult(
          savedAgendas: [updatedAgenda],
          updatedAgendas: [updatedAgenda],
          removedAgendaIds: [deletedId],
          syncedFromServer: true,
        ),
      );
      for (final id in WitaReminderHelper.allNotificationIdsFor(deletedId)) {
        expect(notif.scheduled.containsKey(id), isFalse);
      }
      for (final id in WitaReminderHelper.allNotificationIdsFor('a1')) {
        expect(notif.scheduled.containsKey(id), isTrue);
      }
    });
  });
}
