// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';

/// Model ringkas ormawa yang belum memiliki akun terdaftar.
class OrmawaOption {
  const OrmawaOption({
    required this.id,
    required this.nama,
  });

  final String id;
  final String nama;

  factory OrmawaOption.fromMap(Map<String, dynamic> map) {
    return OrmawaOption(
      id: map['id'] as String,
      nama: map['nama'] as String,
    );
  }
}

/// Exception autentikasi dengan pesan berbahasa Indonesia yang siap ditampilkan ke UI.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak repositori autentikasi ormawa.
abstract class AuthRepository {
  bool get isSignedIn;
  String? get currentUserEmail;

  Future<void> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<List<OrmawaOption>> fetchAvailableOrmawa();

  Future<void> registerAndClaim({
    required String ormawaId,
    required String verificationCode,
    required String email,
    required String password,
  });
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth dan RPC `klaim_ormawa`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({
    SupabaseClient? client,
    Future<void> Function(String email, String password)? signUpFn,
    Future<void> Function(String email, String password)? signInFn,
    Future<void> Function()? signOutFn,
    Future<void> Function(String ormawaId, String code)? claimFn,
    Future<List<Map<String, dynamic>>> Function()? fetchOrmawaFn,
  })  : _client = client,
        _signUpFn = signUpFn,
        _signInFn = signInFn,
        _signOutFn = signOutFn,
        _claimFn = claimFn,
        _fetchOrmawaFn = fetchOrmawaFn;

  final SupabaseClient? _client;
  final Future<void> Function(String email, String password)? _signUpFn;
  final Future<void> Function(String email, String password)? _signInFn;
  final Future<void> Function()? _signOutFn;
  final Future<void> Function(String ormawaId, String code)? _claimFn;
  final Future<List<Map<String, dynamic>>> Function()? _fetchOrmawaFn;

  SupabaseClient get _supabase => _client ?? SupabaseService.client;

  @override
  bool get isSignedIn =>
      SupabaseService.isInitialized && _supabase.auth.currentSession != null;

  @override
  String? get currentUserEmail =>
      SupabaseService.isInitialized ? _supabase.auth.currentUser?.email : null;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _performSignIn(email.trim(), password);
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthError(error.message));
    } catch (error) {
      throw _mapNetworkOrFallback(
        error,
        fallback: 'Gagal masuk. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _performSignOut();
    } catch (error) {
      throw _mapNetworkOrFallback(
        error,
        fallback: 'Gagal keluar dari akun. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<List<OrmawaOption>> fetchAvailableOrmawa() async {
    try {
      final rows = await (_fetchOrmawaFn != null
          ? _fetchOrmawaFn()
          : _supabase
              .from('ormawa')
              .select('id, nama')
              .isFilter('owner_id', null)
              .order('nama', ascending: true));
      return rows.map(OrmawaOption.fromMap).toList();
    } catch (error) {
      throw _mapNetworkOrFallback(
        error,
        fallback: 'Gagal memuat daftar ormawa. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<void> registerAndClaim({
    required String ormawaId,
    required String verificationCode,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedCode = verificationCode.trim();

    try {
      await _performSignUp(trimmedEmail, password);
    } on AuthException catch (error) {
      if (_isEmailAlreadyRegistered(error.message)) {
        try {
          await _performSignIn(trimmedEmail, password);
        } on AuthException catch (signInError) {
          throw AuthFailure(_mapAuthError(signInError.message));
        } catch (signInError) {
          throw _mapNetworkOrFallback(
            signInError,
            fallback: 'Email sudah terdaftar.',
          );
        }
      } else {
        throw AuthFailure(_mapAuthError(error.message));
      }
    } catch (error) {
      throw _mapNetworkOrFallback(
        error,
        fallback: 'Gagal mendaftarkan akun. Silakan coba lagi.',
      );
    }

    try {
      await _performClaim(ormawaId, trimmedCode);
    } catch (error) {
      await _safeSignOut();
      if (error is AuthFailure) rethrow;
      if (error is PostgrestException) {
        throw AuthFailure(_mapClaimError(error.message));
      }
      throw _mapNetworkOrFallback(
        error,
        fallback: _mapClaimError(error.toString()),
      );
    }
  }

  Future<void> _performSignUp(String email, String password) {
    if (_signUpFn != null) return _signUpFn(email, password);
    return _supabase.auth.signUp(email: email, password: password);
  }

  Future<void> _performSignIn(String email, String password) {
    if (_signInFn != null) return _signInFn(email, password);
    return _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> _performSignOut() {
    if (_signOutFn != null) return _signOutFn();
    return _supabase.auth.signOut();
  }

  Future<void> _performClaim(String ormawaId, String code) {
    if (_claimFn != null) return _claimFn(ormawaId, code);
    return _supabase.rpc(
      'klaim_ormawa',
      params: {
        'p_ormawa_id': ormawaId,
        'p_kode': code,
      },
    );
  }

  Future<void> _safeSignOut() async {
    try {
      await _performSignOut();
    } catch (_) {
      // Abaikan kegagalan signOut agar error utama klaim tetap dilaporkan.
    }
  }

  bool _isEmailAlreadyRegistered(String message) {
    final lower = message.toLowerCase();
    return lower.contains('already registered') ||
        lower.contains('already been registered') ||
        lower.contains('email_exists');
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Email atau password salah.';
    }
    if (_isEmailAlreadyRegistered(message)) {
      return 'Email sudah terdaftar.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email akun belum terkonfirmasi.';
    }
    if (lower.contains('network') || lower.contains('socket')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }
    return 'Gagal masuk. Silakan coba lagi.';
  }

  String _mapClaimError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('kode verifikasi')) {
      return 'Kode verifikasi salah.';
    }
    if (lower.contains('sudah memiliki akun')) {
      return 'Ormawa ini sudah memiliki akun terdaftar.';
    }
    if (lower.contains('sudah terhubung ke ormawa lain')) {
      return 'Akun ini sudah terhubung ke ormawa lain.';
    }
    return 'Gagal mengklaim akun ormawa. Silakan coba lagi.';
  }

  AuthFailure _mapNetworkOrFallback(
    Object error, {
    required String fallback,
  }) {
    if (error is AuthFailure) return error;
    if (error is SocketException ||
        error.toString().toLowerCase().contains('clientexception') ||
        error.toString().toLowerCase().contains('socketexception')) {
      return const AuthFailure(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    if (error is TimeoutException) {
      return const AuthFailure(
        'Koneksi ke server habis waktu. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    return AuthFailure(fallback);
  }
}
