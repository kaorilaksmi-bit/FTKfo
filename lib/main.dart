import 'package:flutter/material.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? initError;
  try {
    await SupabaseService.initialize();
  } on StateError catch (error) {
    initError = error.message;
  }

  runApp(FtkfoApp(configError: initError));
}

/// Widget akar aplikasi FTKfo.
class FtkfoApp extends StatelessWidget {
  const FtkfoApp({
    super.key,
    this.configError,
    this.useGoogleFonts = true,
  });

  final String? configError;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FTKfo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
      initialRoute: AppRoutes.welcome,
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
  }
}
