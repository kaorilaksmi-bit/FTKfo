import 'package:flutter/foundation.dart';

import '../data/agenda.dart';
import '../data/agenda_repository.dart';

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
  String? _errorMessage;
  bool _isFromCache = false;

  AgendaStatus get status => _status;
  List<Agenda> get agendas => List<Agenda>.unmodifiable(_agendas);
  String? get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  bool get isLoading => _status == AgendaStatus.loading;

  /// Memuat daftar agenda dari repositori lalu mengurutkan dari waktu mulai terdekat.
  Future<void> loadAgendas() async {
    _status = AgendaStatus.loading;
    _errorMessage = null;
    notifyListeners();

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

    notifyListeners();
  }

  /// Mencoba memuat ulang daftar agenda setelah gagal.
  Future<void> retry() => loadAgendas();
}
