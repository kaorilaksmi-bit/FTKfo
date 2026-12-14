// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import 'ormawa_profile.dart';

/// Exception profil ormawa dengan pesan berbahasa Indonesia.
class OrmawaProfileFailure implements Exception {
  const OrmawaProfileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak repositori profil ormawa.
abstract class OrmawaProfileRepository {
  Future<OrmawaProfile> fetchMyProfile();

  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  });

  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  });
}

/// Implementasi [OrmawaProfileRepository] menggunakan Supabase DB & Storage.
class SupabaseOrmawaProfileRepository implements OrmawaProfileRepository {
  SupabaseOrmawaProfileRepository({
    SupabaseClient? client,
    String? Function()? currentUidFn,
    Future<Map<String, dynamic>?> Function(String uid)? fetchRowFn,
    Future<String> Function(
      String path,
      Uint8List bytes,
      String contentType,
    )? uploadFn,
    Future<List<Map<String, dynamic>>> Function(
      String ormawaId,
      Map<String, dynamic> payload,
    )? updateRowsFn,
  })  : _client = client,
        _currentUidFn = currentUidFn,
        _fetchRowFn = fetchRowFn,
        _uploadFn = uploadFn,
        _updateRowsFn = updateRowsFn;

  static const int maxLogoBytes = 1048576; // 1 MB
  static const Map<String, String> _allowedContentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  final SupabaseClient? _client;
  final String? Function()? _currentUidFn;
  final Future<Map<String, dynamic>?> Function(String uid)? _fetchRowFn;
  final Future<String> Function(
    String path,
    Uint8List bytes,
    String contentType,
  )? _uploadFn;
  final Future<List<Map<String, dynamic>>> Function(
    String ormawaId,
    Map<String, dynamic> payload,
  )? _updateRowsFn;

  SupabaseClient get _supabase => _client ?? SupabaseService.client;

  String? _getCurrentUid() {
    if (_currentUidFn != null) return _currentUidFn();
    if (!SupabaseService.isInitialized) return null;
    return _supabase.auth.currentUser?.id;
  }

  @override
  Future<OrmawaProfile> fetchMyProfile() async {
    final uid = _getCurrentUid();
    if (uid == null) {
      throw const OrmawaProfileFailure('Sesi login tidak ditemukan.');
    }

    try {
      final row = await (_fetchRowFn != null
          ? _fetchRowFn(uid)
          : _supabase
              .from('ormawa')
              .select('id, nama, deskripsi, kontak, logo_url')
              .eq('owner_id', uid)
              .maybeSingle());

      if (row == null) {
        throw const OrmawaProfileFailure(
          'Akun ini belum terhubung ke ormawa mana pun.',
        );
      }
      return OrmawaProfile.fromMap(row);
    } catch (error) {
      throw _mapError(
        error,
        fallback: 'Gagal memuat profil ormawa. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<String> uploadLogo({
    required String ormawaId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final ext = extension.toLowerCase().replaceAll('.', '');
    final contentType = _allowedContentTypes[ext];
    if (contentType == null) {
      throw const OrmawaProfileFailure(
        'Format logo harus JPEG, PNG, atau WebP.',
      );
    }
    if (bytes.lengthInBytes > maxLogoBytes) {
      throw const OrmawaProfileFailure(
        'Ukuran logo melebihi batas maksimal 1 MB.',
      );
    }

    final storagePath = '$ormawaId/logo.$ext';
    try {
      if (_uploadFn != null) {
        return await _uploadFn(storagePath, bytes, contentType);
      }

      await _supabase.storage.from('logo').uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: contentType,
            ),
          );
      return _supabase.storage.from('logo').getPublicUrl(storagePath);
    } catch (error) {
      throw _mapError(
        error,
        fallback: 'Gagal mengunggah logo. Silakan coba lagi.',
      );
    }
  }

  @override
  Future<OrmawaProfile> updateProfile({
    required String ormawaId,
    required String deskripsi,
    required String kontak,
    String? logoUrl,
  }) async {
    final payload = <String, dynamic>{
      'deskripsi': deskripsi.trim(),
      'kontak': {'kontak': kontak.trim()},
      'logo_url': ?logoUrl,
    };

    try {
      final rows = await (_updateRowsFn != null
          ? _updateRowsFn(ormawaId, payload)
          : _supabase
              .from('ormawa')
              .update(payload)
              .eq('id', ormawaId)
              .select('id, nama, deskripsi, kontak, logo_url'));

      if (rows.isEmpty) {
        throw const OrmawaProfileFailure('Akses ditolak');
      }
      return OrmawaProfile.fromMap(rows.first);
    } catch (error) {
      throw _mapError(
        error,
        fallback: 'Gagal menyimpan profil ormawa. Silakan coba lagi.',
      );
    }
  }

  OrmawaProfileFailure _mapError(
    Object error, {
    required String fallback,
  }) {
    if (error is OrmawaProfileFailure) return error;
    if (error is SocketException ||
        error.toString().toLowerCase().contains('clientexception') ||
        error.toString().toLowerCase().contains('socketexception')) {
      return const OrmawaProfileFailure(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    if (error is TimeoutException) {
      return const OrmawaProfileFailure(
        'Koneksi ke server habis waktu. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    if (error is StorageException &&
        error.message.toLowerCase().contains('row-level security')) {
      return const OrmawaProfileFailure('Akses ditolak');
    }
    return OrmawaProfileFailure(fallback);
  }
}
