import 'package:flutter/foundation.dart';

<<<<<<< HEAD
import '../form/agenda_draft.dart';
import '../form/agenda_draft_store.dart';
=======
>>>>>>> origin/main
import 'ormawa_agenda_item.dart';
import 'ormawa_dashboard_repository.dart';

/// Status pemuatan data Dashboard Ormawa.
enum OrmawaDashboardStatus { initial, loading, data, kosong, gagal }

/// Provider state untuk Dashboard Ormawa (`T09`).
class OrmawaDashboardProvider extends ChangeNotifier {
<<<<<<< HEAD
  OrmawaDashboardProvider(
    this._repository, {
    AgendaDraftStore? draftStore,
  }) : _draftStore = draftStore;

  final OrmawaDashboardRepository _repository;
  final AgendaDraftStore? _draftStore;
=======
  OrmawaDashboardProvider(this._repository);

  final OrmawaDashboardRepository _repository;
>>>>>>> origin/main

  OrmawaDashboardStatus _status = OrmawaDashboardStatus.initial;
  String? _ormawaNama;
  String? _logoUrl;
  List<OrmawaAgendaItem> _agendas = const [];
<<<<<<< HEAD
  AgendaDraft? _draft;
=======
>>>>>>> origin/main
  String? _errorMessage;

  OrmawaDashboardStatus get status => _status;
  String? get ormawaNama => _ormawaNama;
  String? get logoUrl => _logoUrl;
  List<OrmawaAgendaItem> get agendas => _agendas;
<<<<<<< HEAD
  AgendaDraft? get draft => _draft;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OrmawaDashboardStatus.loading;

  /// Memuat daftar agenda milik ormawa yang sedang login dan draft lokal jika ada.
=======
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OrmawaDashboardStatus.loading;

  /// Memuat daftar agenda milik ormawa yang sedang login.
>>>>>>> origin/main
  Future<void> loadDashboard() async {
    _status = OrmawaDashboardStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchMyDashboard();
      _ormawaNama = result.ormawaNama;
      _logoUrl = result.logoUrl;
      _agendas = result.agendas;
<<<<<<< HEAD
      if (_draftStore != null) {
        _draft = await _draftStore.loadDraft();
      }
=======
>>>>>>> origin/main
      _status = result.agendas.isEmpty
          ? OrmawaDashboardStatus.kosong
          : OrmawaDashboardStatus.data;
    } on OrmawaDashboardFailure catch (e) {
      _errorMessage = e.message;
      _status = OrmawaDashboardStatus.gagal;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat agenda ormawa.';
      _status = OrmawaDashboardStatus.gagal;
    }
    notifyListeners();
  }

  /// Mencoba memuat ulang dashboard setelah terjadi kegagalan.
  Future<void> retry() => loadDashboard();
}
