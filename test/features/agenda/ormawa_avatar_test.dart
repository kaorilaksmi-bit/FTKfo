import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_colors.dart';
import 'package:ftkfo/features/agenda/presentation/ormawa_avatar.dart';

void main() {
  group('OrmawaAvatar.versionedLogoUrl', () {
    final updatedAt = DateTime.utc(2026, 12, 16, 2, 0, 0);
    final ms = updatedAt.millisecondsSinceEpoch;

    test('appends ?v= when URL has no query string', () {
      expect(
        OrmawaAvatar.versionedLogoUrl(
          'https://example.com/logo.png',
          updatedAt,
        ),
        'https://example.com/logo.png?v=$ms',
      );
    });

    test('appends &v= when URL already has query string', () {
      expect(
        OrmawaAvatar.versionedLogoUrl(
          'https://example.com/logo.png?token=abc',
          updatedAt,
        ),
        'https://example.com/logo.png?token=abc&v=$ms',
      );
    });

    test('returns null when logoUrl is null or blank', () {
      expect(OrmawaAvatar.versionedLogoUrl(null, updatedAt), isNull);
      expect(OrmawaAvatar.versionedLogoUrl('   ', updatedAt), isNull);
    });
  });

  group('OrmawaAvatar widget', () {
    testWidgets('shows exact initials and colors for 5 FTK ormawa when no logo',
        (tester) async {
      const cases = [
        (nama: 'BEM FTK', initials: 'BEM', color: AppColors.darkBlue),
        (nama: 'HMJ TI', initials: 'TI', color: AppColors.ftkBlue),
        (nama: 'HMJ TEK-IN', initials: 'TK', color: Color(0xFF2477D6)),
        (nama: 'Study Club', initials: 'SC', color: Color(0xFF0E7C9B)),
        (nama: 'POKJA', initials: 'PJ', color: Color(0xFF4F63D8)),
      ];

      for (final item in cases) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: OrmawaAvatar(nama: item.nama),
            ),
          ),
        );

        expect(find.text(item.initials), findsOneWidget);
        expect(find.byType(Image), findsNothing);
        final container = tester.widget<Container>(find.byType(Container).first);
        expect(container.color, item.color);
      }
    });

    testWidgets('auto-generates 2-word initials with ftkBlue for unknown name',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OrmawaAvatar(nama: 'Unit Kegiatan Mahasiswa'),
          ),
        ),
      );

      expect(find.text('UK'), findsOneWidget);
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.color, AppColors.ftkBlue);
    });

    testWidgets(
        'renders Image.network with ?v= URL and falls back to initials on image error',
        (tester) async {
      final updatedAt = DateTime.utc(2026, 12, 16, 2, 0, 0);
      final expectedUrl =
          'https://example.com/logo.png?v=${updatedAt.millisecondsSinceEpoch}';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrmawaAvatar(
              nama: 'HMJ TI',
              logoUrl: 'https://example.com/logo.png',
              updatedAt: updatedAt,
            ),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      final provider = image.image as NetworkImage;
      expect(provider.url, expectedUrl);

      // In test environment, HTTP requests fail -> errorBuilder falls back to initials.
      await tester.pumpAndSettle();
      expect(find.text('TI'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsNothing);
    });
  });
}
