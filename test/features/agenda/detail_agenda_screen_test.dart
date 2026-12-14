import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_theme.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/presentation/activity_list_screen.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/detail_agenda_screen.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class _FakeAgendaRepository implements AgendaRepository {
  _FakeAgendaRepository(this.result);

  final AgendaFetchResult result;

  @override
  Future<AgendaFetchResult> fetchAgendas() async => result;
}

Agenda _agenda({
  required String id,
  required DateTime mulai,
  required DateTime selesai,
  double? lat,
  double? lng,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    ormawaNama: 'BEM FTK',
    judul: 'Seminar Nasional $id',
    deskripsi: 'Deskripsi lengkap kegiatan $id.',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'Gedung B FTK',
    lat: lat,
    lng: lng,
    updatedAt: mulai,
  );
}

void main() {
  group('ExternalMapOpener', () {
    test('uses geo URI first when supported', () async {
      final launchedUris = <Uri>[];
      final ok = await ExternalMapOpener.open(
        lat: -8.1165,
        lng: 115.0882,
        canLaunch: (uri) async => uri.scheme == 'geo',
        launcher: (uri, {mode = LaunchMode.platformDefault}) async {
          launchedUris.add(uri);
          return true;
        },
      );

      expect(ok, isTrue);
      expect(launchedUris.single.scheme, 'geo');
    });

    test('falls back to OpenStreetMap web URL when geo fails', () async {
      final launchedUris = <Uri>[];
      final ok = await ExternalMapOpener.open(
        lat: -8.1165,
        lng: 115.0882,
        canLaunch: (_) async => false,
        launcher: (uri, {mode = LaunchMode.platformDefault}) async {
          launchedUris.add(uri);
          return true;
        },
      );

      expect(ok, isTrue);
      expect(launchedUris.single.host, 'www.openstreetmap.org');
    });

    test('returns false without throwing when both fail', () async {
      final ok = await ExternalMapOpener.open(
        lat: -8.1165,
        lng: 115.0882,
        canLaunch: (_) async => false,
        launcher: (_, {mode = LaunchMode.platformDefault}) async => false,
      );

      expect(ok, isFalse);
    });
  });

  group('DetailAgendaScreen', () {
    testWidgets(
        'displays full WITA details, Selesai badge, map preview, and SnackBar on map failure',
        (tester) async {
      // Sabtu, 19 Desember 2026 09:00 - 12:00 WITA
      final mulai = DateTime.utc(2026, 12, 19, 1, 0);
      final selesai = DateTime.utc(2026, 12, 19, 4, 0);
      final nowAfter = DateTime.utc(2026, 12, 19, 5, 0); // 13:00 WITA

      final provider = AgendaProvider(
        _FakeAgendaRepository(
          AgendaFetchResult(
            agendas: [
              _agenda(
                id: 'a1',
                mulai: mulai,
                selesai: selesai,
                lat: -8.1165,
                lng: 115.0882,
              ),
            ],
            isFromCache: false,
          ),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: DetailAgendaScreen(
              agendaId: 'a1',
              nowProvider: () => nowAfter,
              mapPreviewBuilder: (lat, lng) => Text('Preview: $lat,$lng'),
              mapOpener: (_, _) async => false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BEM FTK'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('Seminar Nasional a1'), findsOneWidget);
      expect(find.text('Sabtu, 19 Desember 2026'), findsOneWidget);
      expect(find.text('09.00 – 12.00 WITA'), findsOneWidget);
      expect(find.text('Gedung B FTK'), findsOneWidget);
      expect(find.text('Preview: -8.1165,115.0882'), findsOneWidget);

      await tester.ensureVisible(find.text('Buka peta'));
      await tester.tap(find.text('Buka peta'));
      await tester.pumpAndSettle();

      expect(
        find.text('Gagal membuka aplikasi peta eksternal.'),
        findsOneWidget,
      );
      expect(find.text('0 orang tertarik'), findsOneWidget);
    });

    testWidgets('hides map preview and Buka peta when coordinates are null',
        (tester) async {
      final mulai = DateTime.utc(2026, 12, 19, 1, 0);
      final selesai = DateTime.utc(2026, 12, 19, 4, 0);

      final provider = AgendaProvider(
        _FakeAgendaRepository(
          AgendaFetchResult(
            agendas: [_agenda(id: 'no-loc', mulai: mulai, selesai: selesai)],
            isFromCache: false,
          ),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: DetailAgendaScreen(
              agendaId: 'no-loc',
              nowProvider: () => mulai,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lokasi peta'), findsNothing);
      expect(find.text('Buka peta'), findsNothing);
    });

    testWidgets('shows offline placeholder box for map when from cache',
        (tester) async {
      final mulai = DateTime.utc(2026, 12, 19, 1, 0);
      final selesai = DateTime.utc(2026, 12, 19, 4, 0);

      final provider = AgendaProvider(
        _FakeAgendaRepository(
          AgendaFetchResult(
            agendas: [
              _agenda(
                id: 'offline-map',
                mulai: mulai,
                selesai: selesai,
                lat: -8.1165,
                lng: 115.0882,
              ),
            ],
            isFromCache: true,
          ),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: DetailAgendaScreen(
              agendaId: 'offline-map',
              nowProvider: () => mulai,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Peta butuh internet'), findsOneWidget);
    });

    testWidgets('shows clear message when agenda ID is not found',
        (tester) async {
      final provider = AgendaProvider(
        _FakeAgendaRepository(
          const AgendaFetchResult(agendas: <Agenda>[], isFromCache: false),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: const DetailAgendaScreen(agendaId: 'missing'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Agenda tidak ditemukan atau sudah dihapus.'),
        findsOneWidget,
      );
      expect(find.text('Kembali'), findsOneWidget);
    });

    testWidgets(
        'navigating from ActivityListScreen to DetailAgendaScreen preserves selected date on back',
        (tester) async {
      final fixedNow = DateTime.utc(2026, 12, 15, 4, 0);
      final day20Agenda = _agenda(
        id: 'day20',
        mulai: DateTime.utc(2026, 12, 20, 1, 0),
        selesai: DateTime.utc(2026, 12, 20, 3, 0),
      );

      final provider = AgendaProvider(
        _FakeAgendaRepository(
          AgendaFetchResult(agendas: [day20Agenda], isFromCache: false),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: Scaffold(
              body: ActivityListScreen(nowProvider: () => fixedNow),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();
      expect(find.text('Agenda tanggal 20/12/2026'), findsOneWidget);

      await tester.tap(find.text('Seminar Nasional day20'));
      await tester.pumpAndSettle();
      expect(find.text('Tentang kegiatan'), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Agenda tanggal 20/12/2026'), findsOneWidget);
    });
  });
}
