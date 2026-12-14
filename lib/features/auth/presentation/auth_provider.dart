import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';

/// State management autentikasi ormawa (`Screen -> Provider -> Repository`).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  bool _isLoading = false;
  bool _isLoadingOrmawa = false;
  String? _errorMessage;
  String? _ormawaError;
  List<OrmawaOption> _availableOrmawa = const [];

  bool get isLoading => _isLoading;
  bool get isLoadingOrmawa => _isLoadingOrmawa;
  String? get errorMessage => _errorMessage;
  String? get ormawaError => _ormawaError;
  List<OrmawaOption> get availableOrmawa => _availableOrmawa;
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

  /// Validasi password tidak kosong (untuk login).
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }
    return null;
  }

  /// Validasi password minimal 8 karakter (untuk pendaftaran).
  static String? validateRegisterPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (value.length < 8) {
      return 'Password minimal 8 karakter.';
    }
    return null;
  }

  /// Validasi konfirmasi password harus sama dengan [password].
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }
    if (value != password) {
      return 'Konfirmasi password tidak cocok.';
    }
    return null;
  }

  /// Validasi kode verifikasi tidak kosong.
  static String? validateVerificationCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kode verifikasi wajib diisi.';
    }
    return null;
  }

  /// Menghapus pesan error aktif.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Memuat daftar ormawa yang belum memiliki akun (`owner_id` kosong).
  Future<void> loadAvailableOrmawa() async {
    _isLoadingOrmawa = true;
    _ormawaError = null;
    notifyListeners();

    try {
      _availableOrmawa = await _repository.fetchAvailableOrmawa();
    } on AuthFailure catch (error) {
      _ormawaError = error.message;
    } finally {
      _isLoadingOrmawa = false;
      notifyListeners();
    }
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

  /// Mendaftarkan akun baru dan mengklaim ormawa via `klaim_ormawa`.
  Future<bool> registerAndClaim({
    required String? ormawaId,
    required String verificationCode,
    required String email,
    required String password,
  }) async {
    if (ormawaId == null || ormawaId.isEmpty) {
      _errorMessage = 'Pilih ormawa terlebih dahulu.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.registerAndClaim(
        ormawaId: ormawaId,
        verificationCode: verificationCode.trim(),
        email: email.trim(),
        password: password,
      );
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
