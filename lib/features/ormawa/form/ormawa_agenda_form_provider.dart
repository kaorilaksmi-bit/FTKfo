import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../agenda/data/agenda.dart';
import 'agenda_draft.dart';
import 'agenda_draft_store.dart';
import 'ormawa_agenda_form_repository.dart';

/// Provider untuk Form Agenda tambah/ubah dan 1 draft lokal SQLite (`T10`).
class OrmawaAgendaFormProvider extends ChangeNotifier {
  OrmawaAgendaFormProvider(
    this._repository,
    this._draftStore,
  );

  final OrmawaAgendaFormRepository _repository;
  final AgendaDraftStore _draftStore;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  /// Mengonversi tanggal + jam WITA menjadi UTC untuk disimpan ke Supabase.
  static DateTime witaToUtc(DateTime dateWita, TimeOfDay timeWita) {
    final wita = DateTime.utc(
      dateWita.year,
      dateWita.month,
      dateWita.day,
      timeWita.hour,
      timeWita.minute,
    );
    return wita.subtract(Agenda.witaOffset);
  }

  /// Validasi isian wajib dan aturan jam selesai >= jam mulai pada hari WITA yang sama.
  String? validateInput({
    required String judul,
    required DateTime? tanggal,
    required TimeOfDay? jamMulai,
    required TimeOfDay? jamSelesai,
    required String lokasi,
  }) {
    if (judul.trim().isEmpty) {
      return 'Judul agenda wajib diisi.';
    }
    if (tanggal == null) {
      return 'Tanggal agenda wajib dipilih.';
    }
    if (jamMulai == null) {
      return 'Jam mulai wajib dipilih.';
    }
    if (jamSelesai == null) {
      return 'Jam selesai wajib dipilih.';
    }
    final mulaiMenit = jamMulai.hour * 60 + jamMulai.minute;
    final selesaiMenit = jamSelesai.hour * 60 + jamSelesai.minute;
    if (selesaiMenit < mulaiMenit) {
      return 'Jam selesai harus sama atau setelah jam mulai.';
    }
    if (lokasi.trim().isEmpty) {
      return 'Lokasi agenda wajib diisi.';
    }
    return null;
  }

  /// Menyimpan 1 draft lokal ke SQLite.
  Future<void> saveDraft({
    required String judul,
    required String deskripsi,
    required DateTime? tanggal,
    required TimeOfDay? jamMulai,
    required TimeOfDay? jamSelesai,
    required String lokasi,
  }) async {
    String formatTime(TimeOfDay? t) {
      if (t == null) return '';
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }

    final draft = AgendaDraft(
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      tanggalIso: tanggal?.toIso8601String() ?? '',
      jamMulai: formatTime(jamMulai),
      jamSelesai: formatTime(jamSelesai),
      lokasi: lokasi.trim(),
      updatedAt: DateTime.now().toUtc(),
    );
    await _draftStore.saveDraft(draft);
  }

  /// Menyimpan agenda ke Supabase (tambah atau ubah), mengunggah poster jika ada,
  /// lalu menghapus draft lokal dan poster lama jika berhasil.
  Future<bool> submit({
    String? agendaId,
    required String judul,
    required String deskripsi,
    required DateTime? tanggal,
    required TimeOfDay? jamMulai,
    required TimeOfDay? jamSelesai,
    required String lokasi,
    double? lat,
    double? lng,
    Uint8List? posterBytes,
    String? posterExtension,
    String? existingPosterUrl,
  }) async {
    final validationError = validateInput(
      judul: judul,
      tanggal: tanggal,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      lokasi: lokasi,
    );
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final mulaiUtc = witaToUtc(tanggal!, jamMulai!);
      final selesaiUtc = witaToUtc(tanggal, jamSelesai!);

      String? uploadedPosterUrl;
      if (posterBytes != null && posterExtension != null) {
        uploadedPosterUrl = await _repository.uploadPoster(
          bytes: posterBytes,
          extension: posterExtension,
        );
      }

      if (agendaId == null) {
        await _repository.createAgenda(
          judul: judul.trim(),
          deskripsi: deskripsi.trim(),
          mulaiUtc: mulaiUtc,
          selesaiUtc: selesaiUtc,
          lokasi: lokasi.trim(),
          lat: lat,
          lng: lng,
          posterUrl: uploadedPosterUrl,
        );
      } else {
        await _repository.updateAgenda(
          agendaId: agendaId,
          judul: judul.trim(),
          deskripsi: deskripsi.trim(),
          mulaiUtc: mulaiUtc,
          selesaiUtc: selesaiUtc,
          lokasi: lokasi.trim(),
          lat: lat,
          lng: lng,
          posterUrl: uploadedPosterUrl,
        );
        if (uploadedPosterUrl != null &&
            existingPosterUrl != null &&
            existingPosterUrl.isNotEmpty) {
          await _repository.deletePosterByUrl(existingPosterUrl);
        }
      }

      await _draftStore.clearDraft();
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on OrmawaAgendaFormFailure catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menyimpan agenda: $e';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
