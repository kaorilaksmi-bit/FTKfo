import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';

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
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository([this._client]);

  final SupabaseClient? _client;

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
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (error) {
      throw AuthFailure(_mapAuthError(error.message));
    } on SocketException {
      throw const AuthFailure(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on TimeoutException {
      throw const AuthFailure(
        'Koneksi ke server habis waktu. Periksa jaringan Anda lalu coba lagi.',
      );
    } catch (error) {
      if (error.toString().toLowerCase().contains('clientexception') ||
          error.toString().toLowerCase().contains('socketexception')) {
        throw const AuthFailure(
          'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
        );
      }
      throw const AuthFailure('Gagal masuk. Silakan coba lagi.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } on SocketException {
      throw const AuthFailure(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } catch (_) {
      throw const AuthFailure('Gagal keluar dari akun. Silakan coba lagi.');
    }
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Email atau password salah.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email akun belum terkonfirmasi.';
    }
    if (lower.contains('network') || lower.contains('socket')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }
    return 'Gagal masuk: $message';
  }
}
