import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_colors.dart';
import 'package:ftkfo/core/theme/app_theme.dart';

void main() {
  test('AppTheme.light uses Material 3, FTKfo colors, and Plus Jakarta Sans', () {
    final theme = AppTheme.light(useGoogleFonts: false);

    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, AppColors.white);
    expect(theme.colorScheme.primary, AppColors.ftkBlue);
    expect(theme.colorScheme.secondary, AppColors.darkBlue);
    expect(theme.colorScheme.primaryContainer, AppColors.sky);
    expect(theme.colorScheme.onSurface, AppColors.textPrimary);
    expect(theme.colorScheme.onSurfaceVariant, AppColors.textMuted);
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Plus Jakarta Sans');
  });
}
