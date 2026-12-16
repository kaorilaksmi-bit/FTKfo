import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/agenda/data/agenda_repository.dart';
import 'features/agenda/presentation/agenda_provider.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/community/data/community_repository.dart';
import 'features/community/presentation/community_provider.dart';
import 'features/ormawa/profil/ormawa_profile_provider.dart';
import 'features/ormawa/profil/ormawa_profile_repository.dart';
import 'features/saved/data/reminder_repository.dart';
import 'features/saved/data/saved_repository.dart';
import 'features/saved/presentation/reminder_provider.dart';
import 'features/saved/presentation/saved_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final notificationService = FlutterLocalNotificationService();
  await notificationService.initialize();

  String? initError;
  try {
    await SupabaseService.initialize();
  } on StateError catch (error) {
    initError = error.message;
  }

  runApp(
    FtkfoApp(
      configError: initError,
      notificationService: notificationService,
    ),
  );
}

/// Widget akar aplikasi FTKfo.
class FtkfoApp extends StatelessWidget {
  const FtkfoApp({
    super.key,
    this.configError,
    this.useGoogleFonts = true,
    this.authRepository,
    this.ormawaProfileRepository,
    this.agendaRepository,
    this.communityRepository,
    this.savedRepository,
    this.reminderRepository,
    this.notificationService,
  });

  final String? configError;
  final bool useGoogleFonts;
  final AuthRepository? authRepository;
  final OrmawaProfileRepository? ormawaProfileRepository;
  final AgendaRepository? agendaRepository;
  final CommunityRepository? communityRepository;
  final SavedRepository? savedRepository;
  final ReminderRepository? reminderRepository;
  final LocalNotificationService? notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authRepository ?? SupabaseAuthRepository(),
          ),
        ),
        ChangeNotifierProvider<OrmawaProfileProvider>(
          create: (_) => OrmawaProfileProvider(
            ormawaProfileRepository ?? SupabaseOrmawaProfileRepository(),
          ),
        ),
        ChangeNotifierProvider<AgendaProvider>(
          create: (_) => AgendaProvider(
            agendaRepository ?? SupabaseAgendaRepository(),
          ),
        ),
        ChangeNotifierProvider<CommunityProvider>(
          create: (_) => CommunityProvider(
            communityRepository ?? SupabaseCommunityRepository(),
          ),
        ),
        ChangeNotifierProvider<ReminderProvider>(
          create: (_) => ReminderProvider(
            reminderRepository ??
                LocalReminderRepository(
                  notificationService: notificationService,
                ),
          )..loadPreference(),
        ),
        ChangeNotifierProxyProvider<ReminderProvider, SavedProvider>(
          create: (context) {
            final reminder = context.read<ReminderProvider>();
            return SavedProvider(
              savedRepository ?? SupabaseSavedRepository(),
              onToggleHook: reminder.handleSavedToggled,
              onSyncHook: reminder.handleSavedSynced,
            );
          },
          update: (_, reminder, previous) {
            final provider = previous ??
                SavedProvider(savedRepository ?? SupabaseSavedRepository());
            provider.onToggleHook = reminder.handleSavedToggled;
            provider.onSyncHook = reminder.handleSavedSynced;
            return provider;
          },
        ),
      ],
      child: Builder(
        builder: (context) {
          final isSignedIn = context.read<AuthProvider>().isSignedIn;
          return MaterialApp(
            title: 'FTKfo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
            initialRoute:
                isSignedIn ? AppRoutes.ormawaDashboard : AppRoutes.welcome,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) {
              if (configError == null || child == null) {
                return child ?? const SizedBox.shrink();
              }
              return Stack(
                children: [
                  child,
                  Positioned(
                    left: 16,
                    right: 16,
                    top: MediaQuery.paddingOf(context).top + 8,
                    child: Material(
                      color: AppColors.darkBlue,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          configError!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.white,
                              ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
