import 'package:flutter/foundation.dart';

import '../data/community_ormawa.dart';
import '../data/community_repository.dart';

/// Status state management untuk layar `Community`.
enum CommunityStatus {
  loading,
  data,
  gagal,
}

/// State management daftar ormawa (`Screen -> Provider -> Repository`).
class CommunityProvider extends ChangeNotifier {
  CommunityProvider(this._repository);

  final CommunityRepository _repository;

  CommunityStatus _status = CommunityStatus.loading;
  List<CommunityOrmawa> _ormawaList = const <CommunityOrmawa>[];
  bool _isFromCache = false;
  String? _errorMessage;
  String _searchQuery = '';

  CommunityStatus get status => _status;
  List<CommunityOrmawa> get ormawaList =>
      List<CommunityOrmawa>.unmodifiable(_ormawaList);
  bool get isFromCache => _isFromCache;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Daftar ormawa hasil filter pencarian nama (case-insensitive).
  List<CommunityOrmawa> get filteredOrmawa {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return ormawaList;
    return _ormawaList
        .where((item) => item.nama.toLowerCase().contains(query))
        .toList();
  }

  /// Mengubah kata kunci pencarian nama ormawa.
  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  /// Memuat cache SQLite lebih dulu, lalu menyegarkan data dari Supabase.
  Future<void> loadOrmawa() async {
    _errorMessage = null;

    final cached = await _repository.readCachedOrmawa();
    if (cached.isNotEmpty) {
      _ormawaList = cached;
      _isFromCache = true;
      _status = CommunityStatus.data;
      notifyListeners();
    } else if (_ormawaList.isEmpty) {
      _status = CommunityStatus.loading;
      notifyListeners();
    }

    try {
      final remote = await _repository.fetchAndCacheOrmawa();
      _ormawaList = remote;
      _isFromCache = false;
      _status = CommunityStatus.data;
      _errorMessage = null;
      notifyListeners();
    } on CommunityFailure catch (error) {
      if (_ormawaList.isEmpty) {
        _status = CommunityStatus.gagal;
        _errorMessage = error.message;
      } else {
        _isFromCache = true;
        _status = CommunityStatus.data;
      }
      notifyListeners();
    } catch (_) {
      if (_ormawaList.isEmpty) {
        _status = CommunityStatus.gagal;
        _errorMessage = 'Gagal memuat daftar ormawa. Silakan coba lagi.';
      } else {
        _isFromCache = true;
        _status = CommunityStatus.data;
      }
      notifyListeners();
    }
  }

  /// Mencoba memuat ulang data ormawa.
  Future<void> retry() => loadOrmawa();

  /// Mencari ormawa berdasarkan [id] (jika ada) atau [nama].
  CommunityOrmawa? findOrmawa({String? id, String? nama}) {
    final cleanId = id?.trim() ?? '';
    if (cleanId.isNotEmpty) {
      for (final item in _ormawaList) {
        if (item.id == cleanId) return item;
      }
    }
    final cleanName = nama?.trim().toLowerCase() ?? '';
    if (cleanName.isNotEmpty) {
      for (final item in _ormawaList) {
        if (item.nama.trim().toLowerCase() == cleanName) return item;
      }
    }
    return null;
  }
}
