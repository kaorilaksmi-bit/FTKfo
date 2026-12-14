import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';

class _FakeAgendaRepository implements AgendaRepository {
  AgendaFetchResult? result;
  Object? error;

  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    if (error != null) throw error!;
    return result ??
        const AgendaFetchResult(agendas: <Agenda>[], isFromCache: false);
  }
}

Agenda _agendaWithStart(String id, DateTime mulai) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    judul: 'Agenda $id',
    deskripsi: '',
    mulai: mulai,
    selesai: mulai.add(const Duration(hours: 2)),
    lokasi: 'FTK',
    updatedAt: mulai,
  );
}

void main() {
  group('AgendaProvider', () {
    test('sets loading then data sorted by nearest start time', () async {
      final repo = _FakeAgendaRepository()
        ..result = AgendaFetchResult(
          agendas: [
            _agendaWithStart('later', DateTime.utc(2026, 12, 20, 10, 0)),
            _agendaWithStart('sooner', DateTime.utc(2026, 12, 15, 8, 0)),
          ],
          isFromCache: false,
        );

      final provider = AgendaProvider(repo);
      final statuses = <AgendaStatus>[];
      provider.addListener(() => statuses.add(provider.status));

      await provider.loadAgendas();

      expect(statuses, [AgendaStatus.loading, AgendaStatus.data]);
      expect(provider.status, AgendaStatus.data);
      expect(provider.agendas.map((a) => a.id), ['sooner', 'later']);
      expect(provider.errorMessage, isNull);
    });

    test('sets kosong status when repository returns empty list', () async {
      final repo = _FakeAgendaRepository()
        ..result = const AgendaFetchResult(
          agendas: <Agenda>[],
          isFromCache: true,
        );

      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      expect(provider.status, AgendaStatus.kosong);
      expect(provider.agendas, isEmpty);
      expect(provider.isFromCache, isTrue);
    });

    test('sets gagal status with error message and supports retry', () async {
      final repo = _FakeAgendaRepository()
        ..error = const AgendaFailure('Koneksi gagal.');

      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      expect(provider.status, AgendaStatus.gagal);
      expect(provider.errorMessage, 'Koneksi gagal.');

      repo.error = null;
      repo.result = AgendaFetchResult(
        agendas: [_agendaWithStart('a1', DateTime.utc(2026, 12, 16, 9, 0))],
        isFromCache: false,
      );

      await provider.retry();

      expect(provider.status, AgendaStatus.data);
      expect(provider.agendas, hasLength(1));
      expect(provider.errorMessage, isNull);
    });
  });
}
