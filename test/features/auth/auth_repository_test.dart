import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('SupabaseAuthRepository.registerAndClaim (Opsi B)', () {
    test('signUp berhasil lalu klaim_ormawa berhasil tanpa signOut', () async {
      var signUpCalled = 0;
      var signInCalled = 0;
      var signOutCalled = 0;
      String? claimedId;
      String? claimedCode;

      final repo = SupabaseAuthRepository(
        signUpFn: (_, _) async => signUpCalled++,
        signInFn: (_, _) async => signInCalled++,
        signOutFn: () async => signOutCalled++,
        claimFn: (id, code) async {
          claimedId = id;
          claimedCode = code;
        },
      );

      await repo.registerAndClaim(
        ormawaId: 'ormawa-1',
        verificationCode: ' KODE-123 ',
        email: ' hmjti@undiksha.ac.id ',
        password: 'password123',
      );

      expect(signUpCalled, 1);
      expect(signInCalled, 0);
      expect(signOutCalled, 0);
      expect(claimedId, 'ormawa-1');
      expect(claimedCode, 'KODE-123');
    });

    test(
      'signUp gagal karena email terdaftar lalu signIn berhasil dan klaim berhasil',
      () async {
        var signInCalled = 0;
        var signOutCalled = 0;
        var claimCalled = 0;

        final repo = SupabaseAuthRepository(
          signUpFn: (_, _) async {
            throw const AuthException('User already registered');
          },
          signInFn: (_, _) async => signInCalled++,
          signOutFn: () async => signOutCalled++,
          claimFn: (_, _) async => claimCalled++,
        );

        await repo.registerAndClaim(
          ormawaId: 'ormawa-2',
          verificationCode: 'KODE-OK',
          email: 'hmjti@undiksha.ac.id',
          password: 'password123',
        );

        expect(signInCalled, 1);
        expect(claimCalled, 1);
        expect(signOutCalled, 0);
      },
    );

    test(
      'klaim_ormawa gagal (kode salah) wajib memanggil signOut dan memetakan error',
      () async {
        var signOutCalled = 0;

        final repo = SupabaseAuthRepository(
          signUpFn: (_, _) async {},
          signOutFn: () async => signOutCalled++,
          claimFn: (_, _) async {
            throw const PostgrestException(
              message: 'Kode verifikasi tidak valid',
            );
          },
        );

        await expectLater(
          () => repo.registerAndClaim(
            ormawaId: 'ormawa-1',
            verificationCode: 'SALAH',
            email: 'hmjti@undiksha.ac.id',
            password: 'password123',
          ),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              'Kode verifikasi salah.',
            ),
          ),
        );
        expect(signOutCalled, 1);
      },
    );

    test(
      'klaim_ormawa gagal karena ormawa sudah diambil wajib signOut',
      () async {
        var signOutCalled = 0;

        final repo = SupabaseAuthRepository(
          signUpFn: (_, _) async {},
          signOutFn: () async => signOutCalled++,
          claimFn: (_, _) async {
            throw const PostgrestException(
              message: 'Ormawa ini sudah memiliki akun terdaftar',
            );
          },
        );

        await expectLater(
          () => repo.registerAndClaim(
            ormawaId: 'ormawa-1',
            verificationCode: 'KODE',
            email: 'hmjti@undiksha.ac.id',
            password: 'password123',
          ),
          throwsA(
            isA<AuthFailure>().having(
              (e) => e.message,
              'message',
              'Ormawa ini sudah memiliki akun terdaftar.',
            ),
          ),
        );
        expect(signOutCalled, 1);
      },
    );

    test('tanpa internet memetakan pesan error bahasa Indonesia', () async {
      final repo = SupabaseAuthRepository(
        signUpFn: (_, _) async {
          throw const SocketException('No internet');
        },
      );

      await expectLater(
        () => repo.registerAndClaim(
          ormawaId: 'ormawa-1',
          verificationCode: 'KODE',
          email: 'hmjti@undiksha.ac.id',
          password: 'password123',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.message,
            'message',
            'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
          ),
        ),
      );
    });
  });
}
