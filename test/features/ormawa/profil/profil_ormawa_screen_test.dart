import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/theme/app_theme.dart';
import 'package:ftkfo/features/auth/data/auth_repository.dart';
import 'package:ftkfo/features/auth/presentation/auth_provider.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_provider.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_repository.dart';
import 'package:ftkfo/features/ormawa/profil/profil_ormawa_screen.dart';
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

class _ScreenProfileRepo implements OrmawaProfileRepository {
  bool failLoad = false;
  bool failUpdate = false;

  @override
  Future<OrmawaProfile> fetchMyProfile() async {
    if (failLoad) {
      throw const OrmawaProfileFailure('Tidak ada koneksi internet.');
    }
    return const OrmawaProfile(
      id: 'ormawa-1',
      nama: 'HMJ TI',
      deskripsi: 'Deskripsi awal',
      kontak: '@hmjti',
    );
  }

  @override
  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  }) async {
    return 'https://contoh.supabase.co/storage/v1/object/public/logo/$ormawaId/logo_99.$extension';
  }

  @override
  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  }) async {
    if (failUpdate) {
      throw const OrmawaProfileFailure('Gagal menyimpan ke server.');
    }
    return OrmawaProfile(
      id: ormawaId,
      nama: 'HMJ TI',
      deskripsi: deskripsi,
      kontak: kontak,
      logoUrl: logoUrl,
    );
  }
}

void main() {
  testWidgets(
      'menampilkan error dan tombol Coba lagi saat loadProfile gagal, lalu memuat form saat retry berhasil',
      (tester) async {
    final repo = _ScreenProfileRepo()..failLoad = true;
    final profileProvider = OrmawaProfileProvider(repo);
    final authProvider = AuthProvider(_FakeAuthRepo());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<OrmawaProfileProvider>.value(
            value: profileProvider,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          home: const ProfilOrmawaScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsNothing);

    repo.failLoad = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Simpan Perubahan'), findsOneWidget);
    expect(find.text('HMJ TI'), findsOneWidget);
  });

  testWidgets('menampilkan SnackBar dan kotak error saat Simpan gagal',
      (tester) async {
    final repo = _ScreenProfileRepo()..failUpdate = true;
    final profileProvider = OrmawaProfileProvider(repo);
    final authProvider = AuthProvider(_FakeAuthRepo());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<OrmawaProfileProvider>.value(
            value: profileProvider,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(useGoogleFonts: false),
          home: const ProfilOrmawaScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Gagal menyimpan ke server.'), findsWidgets);
  });
}
