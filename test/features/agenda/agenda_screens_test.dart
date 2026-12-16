import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_theme.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/presentation/activity_list_screen.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_guest_shell_screen.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/beranda_screen.dart';
import 'package:ftkfo/features/agenda/presentation/ormawa_avatar.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';
import 'package:ftkfo/features/community/presentation/community_provider.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';
import 'package:ftkfo/features/saved/presentation/saved_provider.dart';
import 'package:provider/provider.dart';

class _FakeAgendaRepository extends AgendaRepository {
  _FakeAgendaRepository({
    this.result = const AgendaFetchResult(
      agendas: <Agenda>[],
      isFromCache: false,
    ),
    this.error,
  });

  AgendaFetchResult result;
  Object? error;

  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    if (error != null) throw error!;
    return result;
  }
}

Agenda _agenda({
  required String id,
  required String judul,
  required DateTime mulai,
  required DateTime selesai,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    ormawaNama: 'HMJ TI',
    judul: judul,
    deskripsi: 'Deskripsi $judul',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'Aula FTK',
    updatedAt: mulai,
  );
}

Widget _wrapWithProvider(AgendaProvider provider, Widget child) {
  return ChangeNotifierProvider<AgendaProvider>.value(
    value: provider,
    child: MaterialApp(
      theme: AppTheme.light(useGoogleFonts: false),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 15, 4, 0); // 15 Des 2026 12:00 WITA

  final selesaiAgenda = _agenda(
    id: 'done',
    judul: 'Workshop Pagi Selesai',
    mulai: DateTime.utc(2026, 12, 15, 0, 30), // 08:30 WITA
    selesai: DateTime.utc(2026, 12, 15, 2, 0), // 10:00 WITA (lewat)
  );
  final activeAgenda = _agenda(
    id: 'active',
    judul: 'Seminar Sore Aktif',
    mulai: DateTime.utc(2026, 12, 15, 6, 0), // 14:00 WITA
    selesai: DateTime.utc(2026, 12, 15, 8, 0), // 16:00 WITA (aktif)
  );

  group('BerandaScreen', () {
    testWidgets('shows only active agendas and offline banner when from cache',
        (tester) async {
      final repo = _FakeAgendaRepository(
        result: AgendaFetchResult(
          agendas: [selesaiAgenda, activeAgenda],
          isFromCache: true,
        ),
      );
      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      await tester.pumpWidget(
        _wrapWithProvider(
          provider,
          BerandaScreen(nowProvider: () => fixedNow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selamat datang di FTKfo'), findsOneWidget);
      expect(find.text('Cari agenda atau ormawa'), findsOneWidget);
      expect(
        find.text('Mode offline — menampilkan agenda dari cache lokal.'),
        findsOneWidget,
      );
      expect(find.text('Seminar Sore Aktif'), findsOneWidget);
      expect(find.text('Workshop Pagi Selesai'), findsNothing);
      expect(find.text('BEM FTK'), findsOneWidget);
      expect(find.byType(OrmawaAvatar), findsNWidgets(5));
      expect(find.text('BEM'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Tekan Tertarik, dapat pengingat'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Tekan Tertarik, dapat pengingat'), findsOneWidget);
    });

    testWidgets('shows error state and retries when failed', (tester) async {
      final repo = _FakeAgendaRepository(
        error: const AgendaFailure('Gagal memuat agenda.'),
      );
      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      await tester.pumpWidget(
        _wrapWithProvider(
          provider,
          BerandaScreen(nowProvider: () => fixedNow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat agenda.'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      repo.error = null;
      repo.result = AgendaFetchResult(
        agendas: [activeAgenda],
        isFromCache: false,
      );
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Seminar Sore Aktif'), findsOneWidget);
    });
  });

  group('ActivityListScreen', () {
    testWidgets('shows Selesai badge on ended agenda and empty state on empty day',
        (tester) async {
      final repo = _FakeAgendaRepository(
        result: AgendaFetchResult(
          agendas: [selesaiAgenda, activeAgenda],
          isFromCache: false,
        ),
      );
      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      await tester.pumpWidget(
        _wrapWithProvider(
          provider,
          ActivityListScreen(nowProvider: () => fixedNow),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Activity List'), findsOneWidget);
      expect(find.text('Workshop Pagi Selesai'), findsOneWidget);
      expect(find.text('Seminar Sore Aktif'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      // Pilih tanggal 20 Des yang tidak memiliki agenda
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada agenda pada tanggal ini.'), findsOneWidget);
    });
  });

  group('AgendaGuestShellScreen', () {
    testWidgets('switches across 4 tabs and shows Community on T13 and placeholder on T14',
        (tester) async {
      final repo = _FakeAgendaRepository(
        result: AgendaFetchResult(
          agendas: [activeAgenda],
          isFromCache: false,
        ),
      );
      final provider = AgendaProvider(repo);
      final communityProvider = CommunityProvider(_StubCommunityRepository());
      final savedProvider = SavedProvider(
        _StubSavedRepository(),
        isOnlineChecker: () async => true,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AgendaProvider>.value(value: provider),
            ChangeNotifierProvider<CommunityProvider>.value(
              value: communityProvider,
            ),
            ChangeNotifierProvider<SavedProvider>.value(value: savedProvider),
          ],
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: AgendaGuestShellScreen(nowProvider: () => fixedNow),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selamat datang di FTKfo'), findsOneWidget);

      await tester.tap(find.text('Agenda'));
      await tester.pumpAndSettle();
      expect(find.text('Activity List'), findsOneWidget);

      await tester.tap(find.text('Komunitas'));
      await tester.pumpAndSettle();
      expect(find.text('Community'), findsOneWidget);

      await tester.tap(find.text('Tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('Agenda Saya'), findsOneWidget);
    });
  });
}

class _StubSavedRepository implements SavedRepository {
  @override
  Future<String> getOrCreateDeviceId() async => 'dev-1';

  @override
  Future<List<Agenda>> readSavedAgendas() async => const [];

  @override
  Future<Map<String, int>> fetchTertarikCounts() async => const {};

  @override
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda) async =>
      const ToggleTertarikResult(tertarik: false, total: 0);

  @override
  Future<SavedSyncResult> syncSavedAgendas() async => const SavedSyncResult(
        savedAgendas: [],
        updatedAgendas: [],
        removedAgendaIds: [],
        syncedFromServer: true,
      );
}

class _StubCommunityRepository implements CommunityRepository {
  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async => const [
        CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'BEM'),
      ];

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async => const [
        CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'BEM'),
      ];
}
