import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../agenda/data/agenda.dart';
import '../data/saved_repository.dart';

/// Hook sinkronisasi `Agenda Saya` untuk dipakai T15 menjadwalkan/membatalkan pengingat.
typedef SavedSyncHook = Future<void> Function(SavedSyncResult result);

/// Hook perubahan status `Tertarik` untuk dipakai T15 menjadwalkan/membatalkan pengingat.
typedef SavedToggleHook = Future<void> Function(Agenda agenda, bool tertarik);

/// State management untuk fitur `Tertarik` dan `Agenda Saya` (`Screen -> Provider -> Repository`).
class SavedProvider extends ChangeNotifier {
  SavedProvider(
    this._repository, {
    Connectivity? connectivity,
    Future<bool> Function()? isOnlineChecker,
    this.onSyncHook,
    this.onToggleHook,
  })  : _connectivity = connectivity ?? Connectivity(),
        _onlineOverride = isOnlineChecker;

  final SavedRepository _repository;
  final Connectivity _connectivity;
  final Future<bool> Function()? _onlineOverride;

  /// Titik ekstensi untuk T15 saat sinkronisasi `Agenda Saya` selesai.
  SavedSyncHook? onSyncHook;

  /// Titik ekstensi untuk T15 saat status `Tertarik` berubah.
  SavedToggleHook? onToggleHook;

  List<Agenda> _savedAgendas = const <Agenda>[];
  Map<String, int> _counts = const <String, int>{};
  final Set<String> _togglingIds = <String>{};
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;

  List<Agenda> get savedAgendas => List<Agenda>.unmodifiable(_savedAgendas);
  Map<String, int> get counts => Map<String, int>.unmodifiable(_counts);
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  /// Mengembalikan `true` jika [agendaId] sedang dalam proses toggle RPC.
  bool isToggling(String agendaId) => _togglingIds.contains(agendaId);

  /// Mengembalikan `true` jika [agendaId] tersimpan di `Agenda Saya`.
  bool isSaved(String agendaId) =>
      _savedAgendas.any((item) => item.id == agendaId);

  /// Mengembalikan jumlah `Tertarik` untuk [agendaId] (`0` jika belum ada).
  int countFor(String agendaId) => _counts[agendaId] ?? 0;

  /// Mencari agenda tersimpan berdasarkan [agendaId].
  Agenda? findById(String agendaId) {
    for (final item in _savedAgendas) {
      if (item.id == agendaId) return item;
    }
    return null;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _checkOnline() async {
    if (_onlineOverride != null) {
      return _onlineOverride();
    }
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((item) => item != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  /// Memuat `Agenda Saya` dari SQLite (offline-ready), lalu menyegarkan hitungan & sinkron jika online.
  Future<void> loadSavedAndCounts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _savedAgendas = await _repository.readSavedAgendas();
    } catch (_) {
      _savedAgendas = const <Agenda>[];
    }
    notifyListeners();

    final online = await _checkOnline();
    _isOffline = !online;
    if (!online) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final countsFuture = _repository.fetchTertarikCounts();
      final syncFuture = _repository.syncSavedAgendas();
      _counts = await countsFuture;
      final syncResult = await syncFuture;
      _savedAgendas = syncResult.savedAgendas;
      _isOffline = !syncResult.syncedFromServer;
      if (onSyncHook != null && syncResult.syncedFromServer) {
        await onSyncHook!(syncResult);
      }
    } on SavedFailure {
      _isOffline = true;
    } catch (_) {
      _isOffline = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui status konektivitas dan hitungan `Tertarik` (dipanggil saat membuka Detail Agenda).
  Future<void> refreshConnectivityAndCounts() async {
    final online = await _checkOnline();
    _isOffline = !online;
    if (!online) {
      notifyListeners();
      return;
    }
    try {
      _counts = await _repository.fetchTertarikCounts();
    } catch (_) {
      // Abaikan jika gagal sesaat; tetap pertahankan hitungan yang sudah ada.
    }
    notifyListeners();
  }

  /// Menandai atau membatalkan `Tertarik` via RPC `toggle_tertarik`.
  Future<bool> toggleTertarik(Agenda agenda, {DateTime? now}) async {
    if (_togglingIds.contains(agenda.id)) {
      return false;
    }

    final currentlySaved = isSaved(agenda.id);
    if (!currentlySaved && agenda.isSelesaiAt(now ?? DateTime.now())) {
      _errorMessage = 'Agenda yang sudah selesai tidak dapat ditandai.';
      notifyListeners();
      return false;
    }

    final online = await _checkOnline();
    _isOffline = !online;
    if (!online) {
      _errorMessage = 'Butuh koneksi internet untuk menandai Tertarik.';
      notifyListeners();
      return false;
    }

    _togglingIds.add(agenda.id);
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.toggleTertarik(agenda);
      _counts = <String, int>{
        ..._counts,
        agenda.id: result.total,
      };
      _savedAgendas = await _repository.readSavedAgendas();
      if (onToggleHook != null) {
        await onToggleHook!(agenda, result.tertarik);
      }
      return true;
    } on SavedFailure catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal mengubah status Tertarik.';
      return false;
    } finally {
      _togglingIds.remove(agenda.id);
      notifyListeners();
    }
  }
}
