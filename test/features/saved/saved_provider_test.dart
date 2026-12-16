import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';
import 'package:ftkfo/features/saved/presentation/saved_provider.dart';

class _FakeSavedRepository implements SavedRepository {
  List<Agenda> saved = <Agenda>[];
  Map<String, int> counts = <String, int>{};
  Completer<ToggleTertarikResult>? pendingToggle;
  ToggleTertarikResult nextToggleResult =
      const ToggleTertarikResult(tertarik: true, total: 1);
  int toggleCalls = 0;

  @override
  Future<String> getOrCreateDeviceId() async => 'dev-1';

  @override
  Future<List<Agenda>> readSavedAgendas() async => saved;

  @override
  Future<Map<String, int>> fetchTertarikCounts() async => counts;

  @override
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda) async {
    toggleCalls++;
    final res = pendingToggle != null
        ? await pendingToggle!.future
        : nextToggleResult;
    if (res.tertarik) {
      if (!saved.any((e) => e.id == agenda.id)) saved.add(agenda);
    } else {
      saved.removeWhere((e) => e.id == agenda.id);
    }
    return res;
  }

  @override
  Future<SavedSyncResult> syncSavedAgendas() async {
    return SavedSyncResult(
      savedAgendas: saved,
      updatedAgendas: const [],
      removedAgendaIds: const [],
      syncedFromServer: true,
    );
  }
}

Agenda _agenda(String id, {required DateTime start, required DateTime end}) {
  return Agenda(
    id: id,
    ormawaId: 'o1',
    ormawaNama: 'HMJ TI',
    judul: 'Agenda $id',
    deskripsi: 'Desc',
    mulai: start,
    selesai: end,
    lokasi: 'Aula FTK',
    updatedAt: start,
  );
}

void main() {
  group('SavedProvider', () {
    test('countFor defaults to 0 and prevents double-tap while toggling', () async {
      final repo = _FakeSavedRepository();
      final completer = Completer<ToggleTertarikResult>();
      repo.pendingToggle = completer;

      final provider = SavedProvider(
        repo,
        isOnlineChecker: () async => true,
      );
      final now = DateTime.utc(2026, 12, 16, 1, 0);
      final agenda = _agenda(
        'a1',
        start: now.add(const Duration(days: 1)),
        end: now.add(const Duration(days: 1, hours: 2)),
      );

      expect(provider.countFor('a1'), 0);

      final firstCall = provider.toggleTertarik(agenda, now: now);
      await Future<void>.delayed(Duration.zero);
      expect(provider.isToggling('a1'), isTrue);

      final secondCall = await provider.toggleTertarik(agenda, now: now);
      expect(secondCall, isFalse);
      expect(repo.toggleCalls, 1);

      completer.complete(const ToggleTertarikResult(tertarik: true, total: 7));
      expect(await firstCall, isTrue);
      expect(provider.isToggling('a1'), isFalse);
      expect(provider.isSaved('a1'), isTrue);
      expect(provider.countFor('a1'), 7);
    });

    test('blocks toggle when offline or when agenda is Selesai (not yet saved)',
        () async {
      final repo = _FakeSavedRepository();
      var online = false;
      final provider = SavedProvider(
        repo,
        isOnlineChecker: () async => online,
      );
      final now = DateTime.utc(2026, 12, 16, 10, 0);
      final active = _agenda(
        'a1',
        start: now.add(const Duration(hours: 2)),
        end: now.add(const Duration(hours: 4)),
      );
      final selesai = _agenda(
        'a2',
        start: now.subtract(const Duration(hours: 4)),
        end: now.subtract(const Duration(hours: 1)),
      );

      expect(await provider.toggleTertarik(active, now: now), isFalse);
      expect(provider.errorMessage, contains('internet'));
      expect(repo.toggleCalls, 0);

      online = true;
      expect(await provider.toggleTertarik(selesai, now: now), isFalse);
      expect(provider.errorMessage, contains('selesai'));
      expect(repo.toggleCalls, 0);
    });
  });
}
