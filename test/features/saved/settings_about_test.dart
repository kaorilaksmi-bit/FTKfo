import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/config/team_feedback_config.dart';
import 'package:ftkfo/core/routing/app_router.dart';
import 'package:ftkfo/core/routing/app_routes.dart';
import 'package:ftkfo/core/services/local_notification_service.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/agenda/data/ormawa_summary.dart';
import 'package:ftkfo/features/agenda/presentation/agenda_provider.dart';
import 'package:ftkfo/features/agenda/presentation/beranda_screen.dart';
import 'package:ftkfo/features/saved/data/reminder_repository.dart';
import 'package:ftkfo/features/saved/data/saved_local_store.dart';
import 'package:ftkfo/features/saved/presentation/about_us_screen.dart';
import 'package:ftkfo/features/saved/presentation/reminder_provider.dart';
import 'package:ftkfo/features/saved/presentation/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;

class _FakeAgendaRepository implements AgendaRepository {
  List<Agenda> agendas = <Agenda>[];
  int clearCacheCalls = 0;

  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    return AgendaFetchResult(agendas: agendas, isFromCache: false);
  }

  @override
  Future<List<OrmawaSummary>> fetchOrmawaList() async => const [];

  @override
  Future<void> clearCache() async {
    clearCacheCalls++;
    agendas = <Agenda>[];
  }
}

class _InMemorySavedStore implements SavedLocalStore {
  bool reminderEnabled = true;
  final List<Agenda> saved = <Agenda>[];

  @override
  Future<String> getOrCreateDeviceId() async => 'dev-1';

  @override
  Future<bool> getReminderEnabled() async => reminderEnabled;

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    reminderEnabled = enabled;
  }

  @override
  Future<List<Agenda>> readSavedAgendas() async => List<Agenda>.from(saved);

  @override
  Future<void> upsertSavedAgenda(Agenda agenda) async {
    saved.removeWhere((e) => e.id == agenda.id);
    saved.add(agenda);
  }

  @override
  Future<void> deleteSavedAgenda(String agendaId) async {
    saved.removeWhere((e) => e.id == agendaId);
  }
}

class _FakeNotificationService implements LocalNotificationService {
  int cancelAllCalls = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleInexact({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledAt,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }
}

Agenda _makeAgenda(String id) {
  final start = DateTime.utc(2026, 12, 20, 1, 0);
  return Agenda(
    id: id,
    ormawaId: 'o1',
    ormawaNama: 'HMJ TI',
    judul: 'Agenda $id',
    deskripsi: 'Deskripsi',
    mulai: start,
    selesai: start.add(const Duration(hours: 2)),
    lokasi: 'Aula FTK',
    updatedAt: start,
  );
}

void main() {
  group('TeamFeedbackConfig', () {
    test('mailto URI includes all 4 team emails from US06-AC2', () {
      final uri = TeamFeedbackConfig.buildFeedbackMailtoUri();
      expect(uri.scheme, 'mailto');
      expect(uri.path, contains('laksmi.kaori@student.undiksha.ac.id'));
      expect(uri.path, contains('pradhana@student.undiksha.ac.id'));
      expect(uri.path, contains('tina.ellina@student.undiksha.ac.id'));
      expect(uri.path, contains('gabriel.pranata@student.undiksha.ac.id'));
    });
  });

  group('SettingsScreen & AboutUsScreen', () {
    testWidgets(
        'saves reminder toggle, clears cached_agenda without touching saved_agenda, and launches mailto',
        (tester) async {
      final savedStore = _InMemorySavedStore();
      await savedStore.upsertSavedAgenda(_makeAgenda('saved-1'));

      final notifService = _FakeNotificationService();
      final reminderProvider = ReminderProvider(
        LocalReminderRepository(
          localStore: savedStore,
          notificationService: notifService,
        ),
      );

      final agendaRepo = _FakeAgendaRepository()
        ..agendas = [_makeAgenda('cached-1')];
      final agendaProvider = AgendaProvider(agendaRepo);
      await agendaProvider.loadAgendas();

      Uri? launchedUri;

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
            ChangeNotifierProvider<ReminderProvider>.value(
              value: reminderProvider,
            ),
          ],
          child: MaterialApp(
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: SettingsScreen(
              feedbackLauncher: (uri) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Toggle pengingat tersimpan di app_prefs.
      expect(reminderProvider.isEnabled, isTrue);
      await tester.tap(find.text('Pengingat agenda'));
      await tester.pumpAndSettle();
      expect(reminderProvider.isEnabled, isFalse);
      expect(savedStore.reminderEnabled, isFalse);
      expect(notifService.cancelAllCalls, 1);

      // 2. Hapus cache agenda tidak menghapus saved_agenda.
      await tester.tap(find.text('Hapus cache agenda'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus cache agenda?'), findsOneWidget);
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(agendaRepo.clearCacheCalls, 1);
      expect(agendaProvider.agendas, isEmpty);
      expect((await savedStore.readSavedAgendas()).length, 1);
      expect((await savedStore.readSavedAgendas()).first.id, 'saved-1');

      // 3. Feedback membuka mailto ke 4 email tim.
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feedback'));
      await tester.pumpAndSettle();
      expect(launchedUri, isNotNull);
      expect(launchedUri!.scheme, 'mailto');
      expect(launchedUri!.path, contains('tina.ellina@student.undiksha.ac.id'));
    });

    testWidgets('AboutUsScreen displays all 4 full names and NIMs',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AboutUsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('About Us'), findsOneWidget);
      expect(find.text('Ni Komang Laksmi Kaori'), findsOneWidget);
      expect(find.text('NIM 2415051033'), findsOneWidget);
      expect(find.text('I Gede Pradhana Subawa Deningrat'), findsOneWidget);
      expect(find.text('NIM 2415051030'), findsOneWidget);
      expect(find.text('Tina Ellina Wati'), findsOneWidget);
      expect(find.text('NIM 2415051043'), findsOneWidget);
      expect(find.text('Gabriel Pranata Sembiring'), findsOneWidget);
      expect(find.text('NIM 2415051086'), findsOneWidget);
    });

    testWidgets('BerandaScreen gear icon navigates to SettingsScreen',
        (tester) async {
      final agendaProvider = AgendaProvider(_FakeAgendaRepository());
      await agendaProvider.loadAgendas();
      final reminderProvider = ReminderProvider(
        LocalReminderRepository(
          localStore: _InMemorySavedStore(),
          notificationService: _FakeNotificationService(),
        ),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AgendaProvider>.value(value: agendaProvider),
            ChangeNotifierProvider<ReminderProvider>.value(
              value: reminderProvider,
            ),
          ],
          child: MaterialApp(
            onGenerateRoute: AppRouter.onGenerateRoute,
            routes: <String, WidgetBuilder>{
              AppRoutes.settings: (_) => const SettingsScreen(),
            },
            home: const Scaffold(body: BerandaScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}
