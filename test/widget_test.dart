import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/agenda/data/agenda.dart';
import 'package:ftkfo/features/agenda/data/agenda_repository.dart';
import 'package:ftkfo/features/auth/data/auth_repository.dart';
import 'package:ftkfo/features/community/data/community_ormawa.dart';
import 'package:ftkfo/features/community/data/community_repository.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile.dart';
import 'package:ftkfo/features/ormawa/profil/ormawa_profile_repository.dart';
import 'package:ftkfo/features/saved/data/reminder_repository.dart';
import 'package:ftkfo/features/saved/data/saved_repository.dart';
import 'package:ftkfo/main.dart';

class _FakeProfileRepository implements OrmawaProfileRepository {
  OrmawaProfile stored = const OrmawaProfile(
    id: 'ormawa-1',
    nama: 'HMJ TI',
    deskripsi: 'Deskripsi awal',
    kontak: '@hmjti',
  );

  @override
  Future<OrmawaProfile> fetchMyProfile() async => stored;

  @override
  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  }) async =>
      'https://contoh.supabase.co/logo/$ormawaId/logo.$extension';

  @override
  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  }) async {
    stored = stored.copyWith(deskripsi: deskripsi, kontak: kontak);
    return stored;
  }
}

class _FakeAgendaRepository extends AgendaRepository {
  @override
  Future<AgendaFetchResult> fetchAgendas() async {
    return const AgendaFetchResult(agendas: <Agenda>[], isFromCache: false);
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.signedIn = false, this.email});

  bool signedIn;
  String? email;
  AuthFailure? nextError;

  @override
  bool get isSignedIn => signedIn;

  @override
  String? get currentUserEmail => email;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    signedIn = true;
    this.email = email;
  }

  @override
  Future<List<OrmawaOption>> fetchAvailableOrmawa() async {
    if (nextError != null) throw nextError!;
    return const [
      OrmawaOption(id: '1', nama: 'HMJ TI'),
      OrmawaOption(id: '2', nama: 'POKJA'),
    ];
  }

  @override
  Future<void> registerAndClaim({
    required String ormawaId,
    required String verificationCode,
    required String email,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    signedIn = true;
    this.email = email;
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
    email = null;
  }
}

class _FakeSavedRepository implements SavedRepository {
  @override
  Future<String> getOrCreateDeviceId() async => 'dev-test';

  @override
  Future<List<Agenda>> readSavedAgendas() async => const [];

  @override
  Future<Map<String, int>> fetchTertarikCounts() async => const {};

  @override
  Future<ToggleTertarikResult> toggleTertarik(Agenda agenda) async =>
      const ToggleTertarikResult(tertarik: false, total: 0);

  @override
  Future<SavedSyncResult> syncSavedAgendas() async => const SavedSyncResult(
        savedAgendas: [],
        updatedAgendas: [],
        removedAgendaIds: [],
        syncedFromServer: true,
      );
}

class _FakeReminderRepository implements ReminderRepository {
  @override
  Future<bool> isReminderEnabled() async => true;

  @override
  Future<void> setReminderEnabled(bool enabled, {DateTime? now}) async {}

  @override
  Future<void> scheduleForAgenda(Agenda agenda, {DateTime? now}) async {}

  @override
  Future<void> cancelForAgenda(String agendaId) async {}

  @override
  Future<void> rescheduleAll({DateTime? now}) async {}

  @override
  Future<void> syncReminders(SavedSyncResult syncResult, {DateTime? now}) async {}
}

class _FakeCommunityRepository implements CommunityRepository {
  @override
  Future<List<CommunityOrmawa>> readCachedOrmawa() async => const [
        CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'BEM'),
      ];

  @override
  Future<List<CommunityOrmawa>> fetchAndCacheOrmawa() async => const [
        CommunityOrmawa(id: '1', nama: 'BEM FTK', deskripsi: 'BEM'),
      ];
}

void main() {
  testWidgets('Welcome screen tampil dan tombol routing berfungsi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      FtkfoApp(
        useGoogleFonts: false,
        authRepository: _FakeAuthRepository(),
        agendaRepository: _FakeAgendaRepository(),
        communityRepository: _FakeCommunityRepository(),
        savedRepository: _FakeSavedRepository(),
        reminderRepository: _FakeReminderRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FTKfo'), findsOneWidget);
    expect(
      find.text('Semua agenda ormawa FTK, satu aplikasi.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Mulai Jelajahi'));
    await tester.tap(find.text('Mulai Jelajahi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Selamat datang di FTKfo'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk sebagai Ormawa'));
    await tester.tap(find.text('Masuk sebagai Ormawa'));
    await tester.pumpAndSettle();
    expect(find.text('Email ormawa'), findsOneWidget);
  });

  testWidgets('Login Ormawa validasi, error, sukses ke Dashboard, dan keluar', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(
      FtkfoApp(useGoogleFonts: false, authRepository: repo),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk sebagai Ormawa'));
    await tester.tap(find.text('Masuk sebagai Ormawa'));
    await tester.pumpAndSettle();

    // Submit kosong memicu validasi.
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    // Kredensial salah menampilkan pesan error bahasa Indonesia.
    repo.nextError = const AuthFailure('Email atau password salah.');
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'hmjti@undiksha.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'salah123');
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau password salah.'), findsOneWidget);

    // Login berhasil mengarah ke Dashboard sementara dan Keluar kembali ke Welcome.
    repo.nextError = null;
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard ormawa'), findsOneWidget);

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai Jelajahi'), findsOneWidget);
  });

  testWidgets('Sesi tersimpan langsung membuka Dashboard Ormawa', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository(
      signedIn: true,
      email: 'hmjti@undiksha.ac.id',
    );
    await tester.pumpWidget(
      FtkfoApp(useGoogleFonts: false, authRepository: repo),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard ormawa'), findsOneWidget);

  });

  testWidgets('Daftar Ormawa memilih ormawa tersedia dan klaim ke Dashboard', (
    WidgetTester tester,
  ) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(
      FtkfoApp(useGoogleFonts: false, authRepository: repo),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Masuk sebagai Ormawa'));
    await tester.tap(find.text('Masuk sebagai Ormawa'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Ormawa'), findsOneWidget);
    expect(find.text('HMJ TI'), findsOneWidget);
    expect(find.text('POKJA'), findsOneWidget);

    await tester.tap(find.text('HMJ TI'));
    await tester.enterText(find.byType(TextFormField).at(0), 'KODE-HMJ-TI');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'hmjti@undiksha.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');

    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard ormawa'), findsOneWidget);
  });

  testWidgets('Profil Ormawa tampil dari Dashboard, simpan, dan keluar akun', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository(
      signedIn: true,
      email: 'hmjti@undiksha.ac.id',
    );
    final profileRepo = _FakeProfileRepository();

    await tester.pumpWidget(
      FtkfoApp(
        useGoogleFonts: false,
        authRepository: authRepo,
        ormawaProfileRepository: profileRepo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil Ormawa'));
    await tester.pumpAndSettle();

    expect(find.text('Profil Ormawa'), findsOneWidget);
    expect(find.text('Nama ormawa tidak dapat diubah'), findsOneWidget);
    expect(find.text('HMJ TI'), findsOneWidget);


    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Profil ormawa berhasil disimpan.'), findsOneWidget);

    await tester.ensureVisible(find.text('Keluar dari akun'));
    await tester.tap(find.text('Keluar dari akun'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai Jelajahi'), findsOneWidget);
  });
}
