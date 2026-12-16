import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/data/ormawa_summary.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';
import 'package:ftkfo/features/community/presentation/community_provider.dart';
import 'package:ftkfo/features/community/presentation/community_screen.dart';
import 'package:provider/provider.dart';

class _StubCommunityRepository implements CommunityRepository {
  List<CommunityOrmawa> cached = const <CommunityOrmawa>[];
  List<CommunityOrmawa> remote = const <CommunityOrmawa>[];
  Object? remoteError;
  int fetchCalls = 0;

  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async => cached;

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async {
    fetchCalls++;
    if (remoteError != null) throw remoteError!;
    return remote;
  }
}

class _StubAgendaRepository implements AgendaRepository {
  List<Agenda> agendas = const <Agenda>[];

  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    return AgendaFetchResult(agendas: agendas, isFromCache: false);
  }

  @override
  Future<List<OrmawaSummary>> fetchOrmawaList() async => const [];

  @override
  Future<void> clearCache() async {}
}

Widget _wrapScreen({
  required CommunityProvider communityProvider,
  required AgendaProvider agendaProvider,
  DateTime Function()? nowProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<CommunityProvider>.value(value: communityProvider),
      ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: CommunityScreen(nowProvider: nowProvider),
      ),
    ),
  );
}

void main() {
  testWidgets('displays 5 ormawa cards, upcoming count, and filters by search',
      (tester) async {
    final now = DateTime.utc(2026, 12, 16, 1, 0);
    final communityRepo = _StubCommunityRepository()
      ..remote = const [
        CommunityOrmawa(id: 'o1', nama: 'BEM FTK', deskripsi: 'BEM Fakultas'),
        CommunityOrmawa(id: 'o2', nama: 'HMJ TI', deskripsi: 'Himpunan TI'),
        CommunityOrmawa(id: 'o3', nama: 'HMJ TEK-IN', deskripsi: 'Himpunan TEK-IN'),
        CommunityOrmawa(id: 'o4', nama: 'Study Club', deskripsi: 'Kelompok riset'),
        CommunityOrmawa(id: 'o5', nama: 'POKJA', deskripsi: 'Kelompok kerja'),
      ];
    final agendaRepo = _StubAgendaRepository()
      ..agendas = [
        Agenda(
          id: 'a1',
          ormawaId: 'o2',
          ormawaNama: 'HMJ TI',
          judul: 'Pelatihan',
          deskripsi: '',
          mulai: now.add(const Duration(days: 1)),
          selesai: now.add(const Duration(days: 1, hours: 2)),
          lokasi: 'Aula FTK',
          updatedAt: now,
        ),
      ];

    final communityProvider = CommunityProvider(communityRepo);
    final agendaProvider = AgendaProvider(agendaRepo);
    await agendaProvider.loadAgendas();

    await tester.pumpWidget(
      _wrapScreen(
        communityProvider: communityProvider,
        agendaProvider: agendaProvider,
        nowProvider: () => now,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Community'), findsOneWidget);
    expect(find.text('BEM FTK'), findsOneWidget);
    expect(find.text('HMJ TI'), findsOneWidget);
    expect(find.text('1 agenda mendatang'), findsOneWidget);
    expect(find.text('0 agenda mendatang'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('POKJA'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ti');
    await tester.pumpAndSettle();

    expect(find.text('HMJ TI'), findsOneWidget);
    expect(find.text('BEM FTK'), findsNothing);
  });

  testWidgets('shows error and Muat ulang button when offline and cache empty',
      (tester) async {
    final communityRepo = _StubCommunityRepository()
      ..remoteError = const CommunityFailure('Gagal memuat daftar ormawa.');
    final agendaRepo = _StubAgendaRepository();

    final communityProvider = CommunityProvider(communityRepo);
    final agendaProvider = AgendaProvider(agendaRepo);

    await tester.pumpWidget(
      _wrapScreen(
        communityProvider: communityProvider,
        agendaProvider: agendaProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat daftar ormawa.'), findsOneWidget);
    expect(find.text('Muat ulang'), findsOneWidget);

    await tester.tap(find.text('Muat ulang'));
    await tester.pumpAndSettle();
    expect(communityRepo.fetchCalls, greaterThanOrEqualTo(2));
  });
}
