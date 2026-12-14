import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';

/// State management autentikasi ormawa (`Screen -> Provider -> Repository`).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSignedIn => _repository.isSignedIn;
  String? get currentUserEmail => _repository.currentUserEmail;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Validasi format email ormawa.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  /// Validasi password tidak kosong.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }
    return null;
  }

  /// Menghapus pesan error aktif.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Masuk menggunakan [email] dan [password]. Mengembalikan `true` jika berhasil.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signIn(email: email.trim(), password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Keluar dari sesi ormawa saat ini.
  Future<bool> signOut() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
