import 'package:flutter/material.dart';

import '../../features/auth/presentation/welcome_screen.dart';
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
          builder: (_) => const _EmptyDestinationScreen(
            title: 'Beranda',
          ),
        );
      case AppRoutes.ormawaLogin:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _EmptyDestinationScreen(
            title: 'Login Ormawa',
          ),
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
