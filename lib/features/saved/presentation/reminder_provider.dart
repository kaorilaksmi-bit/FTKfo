import 'package:flutter/foundation.dart';

import '../../agenda/data/agenda.dart';
import '../data/reminder_repository.dart';
import '../data/saved_repository.dart';

/// State management pengaturan dan penjadwalan pengingat lokal WITA (`Screen -> Provider -> Repository`).
class ReminderProvider extends ChangeNotifier {
  ReminderProvider(
    this._repository, {
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now;

  final ReminderRepository _repository;
  final DateTime Function() _nowProvider;

  bool _isEnabled = true;
  bool _isLoading = false;

  bool get isEnabled => _isEnabled;
  bool get isLoading => _isLoading;

  /// Memuat status toggle pengingat dari `app_prefs`.
  Future<void> loadPreference() async {
    _isLoading = true;
    notifyListeners();
    try {
      _isEnabled = await _repository.isReminderEnabled();
    } catch (_) {
      _isEnabled = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengubah toggle pengingat (untuk dipakai layar Settings T16).
  ///
  /// `false` membatalkan semua pengingat; `true` menjadwalkan ulang agenda tersimpan yang belum lewat.
  Future<void> setReminderEnabled(bool enabled) async {
    _isEnabled = enabled;
    notifyListeners();
    await _repository.setReminderEnabled(enabled, now: _nowProvider());
  }

  /// Dipanggil saat tombol `Tertarik` berubah status (`SavedProvider.onToggleHook`).
  Future<void> handleSavedToggled(Agenda agenda, bool tertarik) async {
    if (tertarik) {
      await _repository.scheduleForAgenda(agenda, now: _nowProvider());
    } else {
      await _repository.cancelForAgenda(agenda.id);
    }
  }

  /// Dipanggil saat sinkronisasi `Agenda Saya` selesai (`SavedProvider.onSyncHook`).
  Future<void> handleSavedSynced(SavedSyncResult syncResult) async {
    await _repository.syncReminders(syncResult, now: _nowProvider());
  }
}
