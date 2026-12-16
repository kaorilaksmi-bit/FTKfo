import 'package:flutter/material.dart';

import '../../features/agenda/presentation/agenda_guest_shell_screen.dart';
import '../../features/auth/presentation/daftar_ormawa_screen.dart';
import '../../features/auth/presentation/login_ormawa_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/community/presentation/detail_ormawa_screen.dart';
import '../../features/ormawa/dashboard/ormawa_dashboard_screen.dart';
import '../../features/ormawa/profil/profil_ormawa_screen.dart';
import '../../features/saved/presentation/about_us_screen.dart';
import '../../features/saved/presentation/settings_screen.dart';
import '../theme/app_colors.dart';
import 'app_routes.dart';

/// Generator route pusat untuk navigasi antar layar FTKfo.
class AppRouter {
  AppRouter._();

  /// Memetakan [settings] ke halaman tujuan.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.welcome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WelcomeScreen(),
        );
      case AppRoutes.guestHome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AgendaGuestShellScreen(),
        );
      case AppRoutes.detailOrmawa:
        final args = settings.arguments;
        final detailArgs = args is DetailOrmawaArgs ? args : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DetailOrmawaScreen(
            ormawa: detailArgs?.ormawa,
            ormawaId: detailArgs?.ormawaId,
            ormawaNama: detailArgs?.ormawaNama,
            nowProvider: detailArgs?.nowProvider,
          ),
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case AppRoutes.aboutUs:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutUsScreen(),
        );
      case AppRoutes.ormawaLogin:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginOrmawaScreen(),
        );
      case AppRoutes.ormawaRegister:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const DaftarOrmawaScreen(),
        );
      case AppRoutes.ormawaDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OrmawaDashboardScreen(),
        );
      case AppRoutes.ormawaProfile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfilOrmawaScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _EmptyDestinationScreen(
            title: 'Halaman Tidak Ditemukan',
          ),
        );
    }
  }
}

/// Layar kosong sementara sebelum fitur tujuan diimplementasikan pada task berikutnya.
class _EmptyDestinationScreen extends StatelessWidget {
  const _EmptyDestinationScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: Text(title)),
      body: const SizedBox.expand(),
    );
  }
}


