import 'package:flutter/foundation.dart';

import 'ormawa_profile.dart';
import 'ormawa_profile_repository.dart';

/// State management layar Profil Ormawa (`Screen -> Provider -> Repository`).
class OrmawaProfileProvider extends ChangeNotifier {
  OrmawaProfileProvider(this._repository);

  final OrmawaProfileRepository _repository;

  static const int maxDeskripsiLength = 300;
  static const int maxKontakLength = 100;

  OrmawaProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  Uint8List? _pendingLogoBytes;
  String? _pendingLogoExtension;

  OrmawaProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  Uint8List? get pendingLogoBytes => _pendingLogoBytes;

  /// Validasi deskripsi maksimal 300 karakter.
  static String? validateDeskripsi(String? value) {
    if (value != null && value.trim().length > maxDeskripsiLength) {
      return 'Deskripsi maksimal $maxDeskripsiLength karakter.';
    }
    return null;
  }

  /// Validasi kontak maksimal 100 karakter.
  static String? validateKontak(String? value) {
    if (value != null && value.trim().length > maxKontakLength) {
      return 'Kontak maksimal $maxKontakLength karakter.';
    }
    return null;
  }

  /// Menetapkan logo sementara hasil pilihan kamera/galeri yang sudah terkompres.
  void setPendingLogo({
    required Uint8List bytes,
    required String extension,
  }) {
    _pendingLogoBytes = bytes;
    _pendingLogoExtension = extension;
    _errorMessage = null;
    notifyListeners();
  }

  /// Memuat profil ormawa milik akun yang sedang login.
  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.fetchMyProfile();
    } on OrmawaProfileFailure catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengunggah logo (jika ada) dan menyimpan perubahan deskripsi serta kontak.
  Future<bool> saveProfile({
    required String deskripsi,
    required String kontak,
  }) async {
    final current = _profile;
    if (current == null) {
      _errorMessage = 'Profil ormawa belum dimuat.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? newLogoUrl;
      if (_pendingLogoBytes != null && _pendingLogoExtension != null) {
        newLogoUrl = await _repository.uploadLogo(
          ormawaId: current.id,
          bytes: _pendingLogoBytes!,
          extension: _pendingLogoExtension!,
        );
      }

      _profile = await _repository.updateProfile(
        ormawaId: current.id,
        deskripsi: deskripsi,
        kontak: kontak,
        logoUrl: newLogoUrl,
      );
      _pendingLogoBytes = null;
      _pendingLogoExtension = null;
      _isSaving = false;
      notifyListeners();
      return true;
    } on OrmawaProfileFailure catch (error) {
      _errorMessage = error.message;
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}
