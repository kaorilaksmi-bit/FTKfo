import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/data/ormawa_summary.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/detail_agenda_screen.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';
import 'package:ftkfo/features/saved/presentation/agenda_saya_screen.dart';
import 'package:ftkfo/features/saved/presentation/saved_provider.dart';
import 'package:provider/provider.dart';

class _StubAgendaRepository implements AgendaRepository {
  @override
  Future<AgendaFetchResult> fetchAgendas() async =>
      const AgendaFetchResult(agendas: <Agenda>[], isFromCache: false);

  @override
  Future<List<OrmawaSummary>> fetchOrmawaList() async => const [];

  @override
  Future<void> clearCache() async {}
}

class _StubSavedRepository implements SavedRepository {
  List<Agenda> saved = <Agenda>[];
  Map<String, int> counts = <String, int>{};

  @override
  Future<String> getOrCreateDeviceId() async => 'dev-1';

  @override
  Future<List<Agenda>> readSavedAgendas() async => saved;

  @override
  Future<Map<String, int>> fetchTertarikCounts() async => counts;

  @override
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda) async {
    saved.removeWhere((e) => e.id == agenda.id);
    return const ToggleTertarikResult(tertarik: false, total: 0);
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

void main() {
  testWidgets('AgendaSayaScreen shows empty state when no saved agendas',
      (tester) async {
    final savedProvider = SavedProvider(
      _StubSavedRepository(),
      isOnlineChecker: () async => true,
    );
    final agendaProvider = AgendaProvider(_StubAgendaRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SavedProvider>.value(value: savedProvider),
          ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AgendaSayaScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Agenda Saya'), findsOneWidget);
    expect(find.text('Belum ada agenda tersimpan'), findsOneWidget);
  });

  testWidgets(
      'AgendaSayaScreen opens DetailAgendaScreen even when AgendaProvider is empty and unsaves via star',
      (tester) async {
    final now = DateTime.utc(2026, 12, 16, 1, 0);
    final savedAgenda = Agenda(
      id: 'a-saved',
      ormawaId: 'o1',
      ormawaNama: 'HMJ TI',
      judul: 'Pelatihan Software Teknik',
      deskripsi: 'Detail tetap bisa dibuka offline',
      mulai: DateTime.utc(2026, 12, 19, 1, 0),
      selesai: DateTime.utc(2026, 12, 19, 4, 0),
      lokasi: 'Aula FTK',
      updatedAt: now,
    );

    final savedRepo = _StubSavedRepository()
      ..saved = [savedAgenda]
      ..counts = {'a-saved': 12};
    final savedProvider = SavedProvider(
      savedRepo,
      isOnlineChecker: () async => true,
    );
    final agendaProvider = AgendaProvider(_StubAgendaRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SavedProvider>.value(value: savedProvider),
          ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: AgendaSayaScreen(nowProvider: () => now),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pelatihan Software Teknik'), findsOneWidget);
    // Label pengingat T15 tidak ditampilkan pada T14.
    expect(find.textContaining('H-1'), findsNothing);

    // Buka Detail Agenda meski AgendaProvider kosong.
    await tester.tap(find.text('Pelatihan Software Teknik'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailAgendaScreen), findsOneWidget);
    expect(find.text('12 orang tertarik'), findsOneWidget);
    expect(find.text('Tersimpan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Batalkan Tertarik lewat tombol bintang.
    await tester.tap(find.byIcon(Icons.star_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada agenda tersimpan'), findsOneWidget);
  });
}
