import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/agenda/presentation/agenda_guest_shell_screen.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/daftar_ormawa_screen.dart';
import '../../features/auth/presentation/login_ormawa_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/ormawa/dashboard/ormawa_dashboard_screen.dart';
import '../../features/ormawa/profil/profil_ormawa_screen.dart';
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

/// Halaman Dashboard Ormawa sementara untuk memverifikasi sesi login dan keluar akun.
class _TemporaryDashboardScreen extends StatelessWidget {
  const _TemporaryDashboardScreen();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Dashboard Ormawa'),
        actions: [
          IconButton(
            tooltip: 'Profil Ormawa',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.ormawaProfile),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          TextButton.icon(
            onPressed: auth.isLoading
                ? null
                : () async {
                    final ok = await context.read<AuthProvider>().signOut();
                    if (!context.mounted || !ok) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.welcome,
                      (_) => false,
                    );
                  },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
        ],
      ),
      body: Center(
        child: Text(
          auth.currentUserEmail ?? 'Masuk sebagai Ormawa',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
      ),
    );
  }
}
