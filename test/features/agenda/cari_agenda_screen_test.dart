import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_theme.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/beranda_screen.dart';
import 'package:ftkfo/features/agenda/presentation/cari_agenda_screen.dart';
import 'package:provider/provider.dart';

class _FakeAgendaRepository implements AgendaRepository {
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
  required String ormawaNama,
  required DateTime mulai,
  required DateTime selesai,
}) {
  return Agenda(
    id: id,
    ormawaId: 'ormawa-1',
    ormawaNama: ormawaNama,
    judul: judul,
    deskripsi: '',
    mulai: mulai,
    selesai: selesai,
    lokasi: 'Aula FTK',
    updatedAt: mulai,
  );
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 15, 4, 0);
  final agendaTi = _agenda(
    id: 'a1',
    judul: 'Workshop Flutter',
    ormawaNama: 'HMJ TI',
    mulai: DateTime.utc(2026, 12, 16, 1, 0),
    selesai: DateTime.utc(2026, 12, 16, 3, 0),
  );
  final agendaBem = _agenda(
    id: 'a2',
    judul: 'Rapat Akbar FTK',
    ormawaNama: 'BEM FTK',
    mulai: DateTime.utc(2026, 12, 17, 1, 0),
    selesai: DateTime.utc(2026, 12, 17, 3, 0),
  );

  group('CariAgendaScreen', () {
    testWidgets(
        'filters by query/ormawa, shows empty state, and resets filters on Reset Filter tap',
        (tester) async {
      final provider = AgendaProvider(
        _FakeAgendaRepository(
          result: AgendaFetchResult(
            agendas: [agendaTi, agendaBem],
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
            home: CariAgendaScreen(nowProvider: () => fixedNow),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Mode offline — menampilkan agenda dari cache lokal.'),
        findsOneWidget,
      );
      expect(find.text('Workshop Flutter'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Rapat Akbar FTK'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'tidak ada');
      await tester.pumpAndSettle();

      expect(
        find.text('Tidak ada agenda yang sesuai filter.'),
        findsOneWidget,
      );
      expect(
        find.text('Coba ubah kata kunci, pilihan ormawa, atau rentang tanggal.'),
        findsOneWidget,
      );
      expect(find.text('Reset Filter'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset Filter'));
      await tester.pumpAndSettle();

      expect(find.text('Workshop Flutter'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Rapat Akbar FTK'), findsOneWidget);
    });

    testWidgets(
        'filter cards can be collapsed/expanded and selected filter stays active with summary',
        (tester) async {
      final provider = AgendaProvider(
        _FakeAgendaRepository(
          result: AgendaFetchResult(
            agendas: [agendaTi, agendaBem],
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
            home: CariAgendaScreen(nowProvider: () => fixedNow),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pilih HMJ TI saat kartu Ormawa terbuka
      await tester.tap(find.text('HMJ TI'));
      await tester.pumpAndSettle();
      expect(find.text('Workshop Flutter'), findsOneWidget);
      expect(find.text('Rapat Akbar FTK'), findsNothing);

      // Tutup kartu Ormawa -> filter HMJ TI tetap aktif & ringkasan tampil di header kartu
      await tester.tap(find.text('Ormawa'));
      await tester.pumpAndSettle();
      expect(find.text('Workshop Flutter'), findsOneWidget);
      expect(find.text('Rapat Akbar FTK'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('filter-card-ormawa')),
          matching: find.text('HMJ TI'),
        ),
        findsWidgets,
      );

      // Tutup lalu buka kembali kartu Tanggal -> tetap aman & pilihan terlihat
      await tester.tap(find.text('Minggu Ini'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tanggal'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('filter-card-tanggal')),
          matching: find.text('Minggu Ini'),
        ),
        findsWidgets,
      );

      // Buka kembali kartu Ormawa
      await tester.tap(find.text('Ormawa'));
      await tester.pumpAndSettle();
      expect(find.text('Semua Ormawa'), findsOneWidget);
    });

    testWidgets('shows error state with retry when failed and cache empty',
        (tester) async {
      final repo = _FakeAgendaRepository(
        error: const AgendaFailure('Gagal memuat agenda.'),
      );
      final provider = AgendaProvider(repo);
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: CariAgendaScreen(nowProvider: () => fixedNow),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat agenda.'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.text('Tidak ada agenda yang sesuai filter.'), findsNothing);
    });

    testWidgets('Beranda search bar navigates to CariAgendaScreen',
        (tester) async {
      final provider = AgendaProvider(
        _FakeAgendaRepository(
          result: AgendaFetchResult(agendas: [agendaTi], isFromCache: false),
        ),
      );
      await provider.loadAgendas();

      await tester.pumpWidget(
        ChangeNotifierProvider<AgendaProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.light(useGoogleFonts: false),
            home: Scaffold(
              body: BerandaScreen(nowProvider: () => fixedNow),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cari agenda atau ormawa'));
      await tester.pumpAndSettle();

      expect(find.text('Cari dan Filter Agenda'), findsOneWidget);
    });
  });
}
