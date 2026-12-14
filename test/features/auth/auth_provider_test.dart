import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/features/auth/data/auth_repository.dart';
import 'package:ftkfo/features/auth/presentation/auth_provider.dart';

class _FakeAuthRepository implements AuthRepository {
  bool signedIn = false;
  String? email;
  String? lastTrimmedEmail;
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
    lastTrimmedEmail = email;
    if (nextError != null) {
      throw nextError!;
    }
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
    if (nextError != null) {
      throw nextError!;
    }
    signedIn = false;
    email = null;
  }
}

void main() {
  group('AuthProvider validation', () {
    test('validateEmail rejects empty and invalid formats', () {
      expect(AuthProvider.validateEmail(''), 'Email wajib diisi.');
      expect(AuthProvider.validateEmail('   '), 'Email wajib diisi.');
      expect(AuthProvider.validateEmail('hmjti'), 'Format email tidak valid.');
      expect(
        AuthProvider.validateEmail('hmjti@undiksha'),
        'Format email tidak valid.',
      );
      expect(AuthProvider.validateEmail('hmjti@undiksha.ac.id'), isNull);
    });

    test('validatePassword rejects empty password', () {
      expect(AuthProvider.validatePassword(null), 'Password wajib diisi.');
      expect(AuthProvider.validatePassword(''), 'Password wajib diisi.');
      expect(AuthProvider.validatePassword('rahasia123'), isNull);
    });

    test('validateRegisterPassword requires minimum 8 characters', () {
      expect(
        AuthProvider.validateRegisterPassword('1234567'),
        'Password minimal 8 karakter.',
      );
      expect(AuthProvider.validateRegisterPassword('12345678'), isNull);
    });

    test('validateConfirmPassword checks match', () {
      expect(
        AuthProvider.validateConfirmPassword('12345678', 'abcdefgh'),
        'Konfirmasi password tidak cocok.',
      );
      expect(
        AuthProvider.validateConfirmPassword('12345678', '12345678'),
        isNull,
      );
    });

    test('validateVerificationCode rejects empty value', () {
      expect(
        AuthProvider.validateVerificationCode('  '),
        'Kode verifikasi wajib diisi.',
      );
      expect(AuthProvider.validateVerificationCode('KODE-1'), isNull);
    });
  });

  group('AuthProvider signIn and signOut', () {
    test('signIn succeeds, trims email, and updates state', () async {
      final repo = _FakeAuthRepository();
      final provider = AuthProvider(repo);

      final result = await provider.signIn(
        email: '  hmjti@undiksha.ac.id  ',
        password: 'password123',
      );

      expect(result, isTrue);
      expect(provider.isSignedIn, isTrue);
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, isFalse);
      expect(repo.lastTrimmedEmail, 'hmjti@undiksha.ac.id');
    });

    test('signIn failure stores Indonesian error message', () async {
      final repo = _FakeAuthRepository()
        ..nextError = const AuthFailure('Email atau password salah.');
      final provider = AuthProvider(repo);

      final result = await provider.signIn(
        email: 'hmjti@undiksha.ac.id',
        password: 'salah',
      );

      expect(result, isFalse);
      expect(provider.isSignedIn, isFalse);
      expect(provider.errorMessage, 'Email atau password salah.');
      expect(provider.isLoading, isFalse);
    });

    test('signOut clears active session', () async {
      final repo = _FakeAuthRepository()
        ..signedIn = true
        ..email = 'hmjti@undiksha.ac.id';
      final provider = AuthProvider(repo);

      final result = await provider.signOut();

      expect(result, isTrue);
      expect(provider.isSignedIn, isFalse);
      expect(provider.currentUserEmail, isNull);
    });
  });
}
