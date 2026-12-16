import 'package:flutter/foundation.dart';

import '../form/agenda_draft.dart';
import '../form/agenda_draft_store.dart';
import 'ormawa_agenda_item.dart';
import 'ormawa_dashboard_repository.dart';

/// Status pemuatan data Dashboard Ormawa.
enum OrmawaDashboardStatus { initial, loading, data, kosong, gagal }

/// Provider state untuk Dashboard Ormawa (`T09`).
class OrmawaDashboardProvider extends ChangeNotifier {
  OrmawaDashboardProvider(
    this._repository, {
    AgendaDraftStore? draftStore,
  // ignore: prefer_initializing_formals
  }) : _draftStore = draftStore;

  final OrmawaDashboardRepository _repository;
  final AgendaDraftStore? _draftStore;

  OrmawaDashboardStatus _status = OrmawaDashboardStatus.initial;
  String? _ormawaNama;
  String? _logoUrl;
  List<OrmawaAgendaItem> _agendas = const [];
  AgendaDraft? _draft;
  String? _errorMessage;

  OrmawaDashboardStatus get status => _status;
  String? get ormawaNama => _ormawaNama;
  String? get logoUrl => _logoUrl;
  List<OrmawaAgendaItem> get agendas => _agendas;
  AgendaDraft? get draft => _draft;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OrmawaDashboardStatus.loading;

  /// Memuat daftar agenda milik ormawa yang sedang login dan draft lokal jika ada.
  /// Jika [silent] bernilai `true`, data yang sudah tampil dipertahankan tanpa spinner penuh.
  Future<void> loadDashboard({bool silent = false}) async {
    final hasExistingContent = _status == OrmawaDashboardStatus.data ||
        _status == OrmawaDashboardStatus.kosong;
    if (!silent || !hasExistingContent) {
      _status = OrmawaDashboardStatus.loading;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final result = await _repository.fetchMyDashboard();
      _ormawaNama = result.ormawaNama;
      _logoUrl = result.logoUrl;
      _agendas = result.agendas;
      if (_draftStore != null) {
        _draft = await _draftStore.loadDraft();
      }
      _status = result.agendas.isEmpty
          ? OrmawaDashboardStatus.kosong
          : OrmawaDashboardStatus.data;
    } on OrmawaDashboardFailure catch (e) {
      if (!silent || !hasExistingContent) {
        _errorMessage = e.message;
        _status = OrmawaDashboardStatus.gagal;
      }
    } catch (_) {
      if (!silent || !hasExistingContent) {
        _errorMessage = 'Terjadi kesalahan saat memuat agenda ormawa.';
        _status = OrmawaDashboardStatus.gagal;
      }
    }
    notifyListeners();
  }

  /// Mencoba memuat ulang dashboard setelah terjadi kegagalan.
  Future<void> retry() => loadDashboard();

  /// Menghapus agenda milik ormawa yang sedang login.
  Future<bool> deleteAgenda(OrmawaAgendaItem item) async {
    _errorMessage = null;
    try {
      await _repository.deleteAgenda(
        agendaId: item.agenda.id,
        posterUrl: item.agenda.posterUrl,
      );
      _agendas =
          _agendas.where((e) => e.agenda.id != item.agenda.id).toList();
      _status = _agendas.isEmpty
          ? OrmawaDashboardStatus.kosong
          : OrmawaDashboardStatus.data;
      notifyListeners();
      return true;
    } on OrmawaDashboardFailure catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat menghapus agenda.';
      notifyListeners();
      return false;
    }
  }
}
