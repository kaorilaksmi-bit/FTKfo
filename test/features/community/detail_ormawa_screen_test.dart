import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/data/ormawa_summary.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/detail_agenda_screen.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';
import 'package:ftkfo/features/community/presentation/community_provider.dart';
import 'package:ftkfo/features/community/presentation/detail_ormawa_screen.dart';
import 'package:provider/provider.dart';

class _StubCommunityRepository implements CommunityRepository {
  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async => const [];

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async => const [];
}

class _StubAgendaRepository implements AgendaRepository {
  List<Agenda> agendas = const <Agenda>[];

  @override
  Future<AgendaFetchResult> fetchAgendas() async =>
      AgendaFetchResult(agendas: agendas, isFromCache: false);

  @override
  Future<List<OrmawaSummary>> fetchOrmawaList() async => const [];

  @override
  Future<void> clearCache() async {}
}

void main() {
  testWidgets(
      'DetailOrmawaScreen shows profile, kontak, active & Selesai agendas, and opens DetailAgendaScreen',
      (tester) async {
    final now = DateTime.utc(2026, 12, 16, 1, 0);
    const ormawa = CommunityOrmawa(
      id: 'o2',
      nama: 'HMJ TI',
      deskripsi: 'Himpunan mahasiswa jurusan di FTK.',
      kontak: {'kontak': 'IG: @hmjti_undiksha'},
    );

    final activeAgenda = Agenda(
      id: 'a-active',
      ormawaId: 'o2',
      ormawaNama: 'HMJ TI',
      judul: 'Pelatihan Software Teknik',
      deskripsi: 'Workshop Flutter',
      mulai: DateTime.utc(2026, 12, 19, 1, 0),
      selesai: DateTime.utc(2026, 12, 19, 4, 0),
      lokasi: 'Aula FTK',
      updatedAt: now,
    );
    final pastAgenda = Agenda(
      id: 'a-past',
      ormawaId: 'o2',
      ormawaNama: 'HMJ TI',
      judul: 'Seminar Karier IT',
      deskripsi: 'Sudah lewat',
      mulai: DateTime.utc(2026, 12, 5, 1, 0),
      selesai: DateTime.utc(2026, 12, 5, 4, 0),
      lokasi: 'Aula FTK',
      updatedAt: now,
    );

    final agendaRepo = _StubAgendaRepository()
      ..agendas = [pastAgenda, activeAgenda];
    final agendaProvider = AgendaProvider(agendaRepo);
    await agendaProvider.loadAgendas();

    final communityProvider = CommunityProvider(_StubCommunityRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CommunityProvider>.value(
            value: communityProvider,
          ),
          ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
        ],
        child: MaterialApp(
          home: DetailOrmawaScreen(
            ormawa: ormawa,
            nowProvider: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HMJ TI'), findsOneWidget);
    expect(find.text('Himpunan mahasiswa jurusan di FTK.'), findsOneWidget);
    expect(find.text('1 agenda mendatang'), findsOneWidget);
    expect(find.text('Kontak'), findsOneWidget);
    expect(find.text('IG: @hmjti_undiksha'), findsOneWidget);

    expect(find.text('Pelatihan Software Teknik'), findsOneWidget);
    expect(find.text('Seminar Karier IT'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);

    // Active agenda appears above past agenda.
    final activeTop =
        tester.getTopLeft(find.text('Pelatihan Software Teknik')).dy;
    final pastTop = tester.getTopLeft(find.text('Seminar Karier IT')).dy;
    expect(activeTop, lessThan(pastTop));

    // Tapping active agenda opens DetailAgendaScreen.
    await tester.tap(find.text('Pelatihan Software Teknik'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailAgendaScreen), findsOneWidget);
  });
}
