import 'package:flutter/foundation.dart';

import '../data/agenda.dart';
import '../data/agenda_repository.dart';
import '../data/ormawa_summary.dart';

/// Status state management untuk daftar agenda (`loading`, `data`, `kosong`, `gagal`).
enum AgendaStatus {
  loading,
  data,
  kosong,
  gagal,
}

/// State management daftar agenda (`Screen -> Provider -> Repository`).
class AgendaProvider extends ChangeNotifier {
  AgendaProvider(this._repository);

  final AgendaRepository _repository;

  AgendaStatus _status = AgendaStatus.loading;
  List<Agenda> _agendas = const <Agenda>[];
  List<OrmawaSummary> _ormawaList = OrmawaSummary.defaultList();
  String? _errorMessage;
  bool _isFromCache = false;

  AgendaStatus get status => _status;
  List<Agenda> get agendas => List<Agenda>.unmodifiable(_agendas);
  List<OrmawaSummary> get ormawaList =>
      List<OrmawaSummary>.unmodifiable(_ormawaList);
  String? get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  bool get isLoading => _status == AgendaStatus.loading;

  /// Memuat daftar agenda dan ringkasan ormawa tanpa menggagalkan agenda bila ormawa gagal dimuat.
  Future<void> loadAgendas() async {
    _status = AgendaStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final ormawaFuture = _loadOrmawaSafely();

    try {
      final result = await _repository.fetchAgendas();
      final sorted = List<Agenda>.from(result.agendas)
        ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));

      _agendas = sorted;
      _isFromCache = result.isFromCache;
      _status = sorted.isEmpty ? AgendaStatus.kosong : AgendaStatus.data;
    } on AgendaFailure catch (error) {
      _errorMessage = error.message;
      _status = AgendaStatus.gagal;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat agenda.';
      _status = AgendaStatus.gagal;
    }

    await ormawaFuture;
    notifyListeners();
  }

  Future<void> _loadOrmawaSafely() async {
    try {
      final fetched = await _repository.fetchOrmawaList();
      _ormawaList = fetched.isEmpty
          ? OrmawaSummary.defaultList()
          : OrmawaSummary.normalizeAndSort(fetched);
    } catch (_) {
      _ormawaList = OrmawaSummary.defaultList();
    }
  }

  /// Mencoba memuat ulang daftar agenda setelah gagal.
  Future<void> retry() => loadAgendas();

  /// Menghapus cache agenda umum (`cached_agenda` & poster cache) tanpa menyentuh `Agenda Saya`.
  Future<void> clearCache() async {
    await _repository.clearCache();
    _agendas = const <Agenda>[];
    _isFromCache = false;
    _errorMessage = null;
    _status = AgendaStatus.kosong;
    notifyListeners();
  }
}
