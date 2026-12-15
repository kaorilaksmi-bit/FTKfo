import 'package:flutter/foundation.dart';

import 'ormawa_agenda_item.dart';
import 'ormawa_dashboard_repository.dart';

/// Status pemuatan data Dashboard Ormawa.
enum OrmawaDashboardStatus { initial, loading, data, kosong, gagal }

/// Provider state untuk Dashboard Ormawa (`T09`).
class OrmawaDashboardProvider extends ChangeNotifier {
  OrmawaDashboardProvider(this._repository);

  final OrmawaDashboardRepository _repository;

  OrmawaDashboardStatus _status = OrmawaDashboardStatus.initial;
  String? _ormawaNama;
  String? _logoUrl;
  List<OrmawaAgendaItem> _agendas = const [];
  String? _errorMessage;

  OrmawaDashboardStatus get status => _status;
  String? get ormawaNama => _ormawaNama;
  String? get logoUrl => _logoUrl;
  List<OrmawaAgendaItem> get agendas => _agendas;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == OrmawaDashboardStatus.loading;

  /// Memuat daftar agenda milik ormawa yang sedang login.
  Future<void> loadDashboard() async {
    _status = OrmawaDashboardStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchMyDashboard();
      _ormawaNama = result.ormawaNama;
      _logoUrl = result.logoUrl;
      _agendas = result.agendas;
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
