import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_theme.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/auth/data/auth_repository.dart';
import 'package:ftkfo/features/auth/presentation/auth_provider.dart';
import 'package:ftkfo/features/ormawa/dashboard/ormawa_agenda_item.dart';
import 'package:ftkfo/features/ormawa/dashboard/ormawa_dashboard_repository.dart';
import 'package:ftkfo/features/ormawa/dashboard/ormawa_dashboard_screen.dart';
import 'package:provider/provider.dart';

class _FakeAuthRepo implements AuthRepository {
  @override
  String? get currentUserEmail => 'hmjti@undiksha.ac.id';

  @override
  bool get isSignedIn => true;

  @override
  Future<List<OrmawaOption>> fetchAvailableOrmawa() async => const [];

  @override
  Future<void> registerAndClaim({
    required String ormawaId,
    required String verificationCode,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

class _FakeDashboardRepository implements OrmawaDashboardRepository {
  _FakeDashboardRepository(this.items);

  final List<OrmawaAgendaItem> items;
  final List<String> deletedIds = <String>[];

  @override
  Future<OrmawaDashboardData> fetchMyDashboard() async {
    return OrmawaDashboardData(
      ormawaId: 'ormawa-1',
      ormawaNama: 'HMJ TI',
      agendas: List<OrmawaAgendaItem>.from(items),
    );
  }

  @override
  Future<void> deleteAgenda({
    required String agendaId,
    String? posterUrl,
  }) async {
    deletedIds.add(agendaId);
    items.removeWhere((item) => item.agenda.id == agendaId);
  }
}

OrmawaAgendaItem _item({
  required String id,
  required String judul,
  required DateTime mulai,
  required DateTime selesai,
  int tertarikCount = 2,
}) {
  return OrmawaAgendaItem(
    agenda: Agenda(
      id: id,
      ormawaId: 'ormawa-1',
      ormawaNama: 'HMJ TI',
      judul: judul,
      deskripsi: 'Deskripsi',
      mulai: mulai,
      selesai: selesai,
      lokasi: 'Aula FTK',
      updatedAt: mulai,
    ),
    tertarikCount: tertarikCount,
  );
}

void main() {
  testWidgets(
      'kartu selesai punya tombol hapus (tanpa edit), dialog khusus, konfirmasi hapus menurunkan hitungan Selesai, dan Batal tidak menghapus',
      (tester) async {
    final now = DateTime.now().toUtc();
    final activeItem = _item(
      id: 'active-1',
      judul: 'Workshop Aktif',
      mulai: now.add(const Duration(days: 1)),
      selesai: now.add(const Duration(days: 1, hours: 2)),
      tertarikCount: 3,
    );
    final selesaiItem = _item(
      id: 'done-1',
      judul: 'Seminar Selesai',
      mulai: now.subtract(const Duration(days: 2, hours: 2)),
      selesai: now.subtract(const Duration(days: 2)),
      tertarikCount: 5,
    );

    final repo = _FakeDashboardRepository([activeItem, selesaiItem]);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => AuthProvider(_FakeAuthRepo()),
        child: MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          home: OrmawaDashboardScreen(repository: repo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Workshop Aktif'), findsOneWidget);
    expect(find.text('Seminar Selesai'), findsOneWidget);
    // Hanya 1 tombol Edit (milik kartu aktif) dan 2 tombol Hapus (aktif + selesai).
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.byTooltip('Hapus'), findsNWidgets(2));

    // Ketuk Batal pada agenda selesai -> tidak menghapus.
    await tester.tap(find.byTooltip('Hapus').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Agenda ini juga akan hilang dari Agenda Saya pengunjung.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(repo.deletedIds, isEmpty);
    expect(find.text('Seminar Selesai'), findsOneWidget);

    // Ketuk Hapus pada agenda selesai dan konfirmasi -> kartu hilang & Selesai turun jadi 0.
    await tester.tap(find.byTooltip('Hapus').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(repo.deletedIds, ['done-1']);
    expect(find.text('Seminar Selesai'), findsNothing);
    expect(find.text('0'), findsOneWidget);

    // Dialog agenda aktif tidak memuat kalimat tambahan Agenda Saya.
    await tester.tap(find.byTooltip('Hapus').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Agenda ini juga akan hilang dari Agenda Saya pengunjung.'),
      findsNothing,
    );
  });
}
