import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/main.dart';

void main() {
  testWidgets('Welcome screen tampil dan tombol routing berfungsi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FtkfoApp(useGoogleFonts: false));
    await tester.pumpAndSettle();

    expect(find.text('FTKfo'), findsOneWidget);
    expect(
      find.text('Semua agenda ormawa FTK, satu aplikasi.'),
      findsOneWidget,
    );
    expect(find.text('Mulai Jelajahi'), findsOneWidget);
    expect(find.text('Masuk sebagai Ormawa'), findsOneWidget);

    await tester.ensureVisible(find.text('Mulai Jelajahi'));
    await tester.tap(find.text('Mulai Jelajahi'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Mulai Jelajahi'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk sebagai Ormawa'));
    await tester.tap(find.text('Masuk sebagai Ormawa'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Login Ormawa'), findsOneWidget);
  });
}
