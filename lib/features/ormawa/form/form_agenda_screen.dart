import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../agenda/data/agenda.dart';
import '../../agenda/presentation/agenda_shared_widgets.dart';
import '../../agenda/presentation/agenda_wita_helper.dart';
import '../../location/location_picker_result.dart';
import '../../location/pilih_lokasi_screen.dart';
import 'agenda_draft.dart';
import 'agenda_draft_store.dart';
import 'ormawa_agenda_form_provider.dart';
import 'ormawa_agenda_form_repository.dart';

/// Layar Form Agenda tambah dan ubah (`T10`) sesuai desain `12 Form Agenda.png`.
class FormAgendaScreen extends StatelessWidget {
  const FormAgendaScreen({
    super.key,
    this.initialAgenda,
    this.initialDraft,
    this.repository,
    this.draftStore,
  });

  final Agenda? initialAgenda;
  final AgendaDraft? initialDraft;
  final OrmawaAgendaFormRepository? repository;
  final AgendaDraftStore? draftStore;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrmawaAgendaFormProvider>(
      create: (_) => OrmawaAgendaFormProvider(
        repository ?? SupabaseOrmawaAgendaFormRepository(),
        draftStore ?? SqliteAgendaDraftStore(),
      ),
      child: _FormAgendaView(
        initialAgenda: initialAgenda,
        initialDraft: initialDraft,
      ),
    );
  }
}

class _FormAgendaView extends StatefulWidget {
  const _FormAgendaView({
    this.initialAgenda,
    this.initialDraft,
  });

  final Agenda? initialAgenda;
  final AgendaDraft? initialDraft;

  @override
  State<_FormAgendaView> createState() => _FormAgendaViewState();
}

class _FormAgendaViewState extends State<_FormAgendaView> {
  final _judulController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _deskripsiController = TextEditingController();

  DateTime? _tanggal;
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  Uint8List? _posterBytes;
  String? _posterExtension;
  String? _existingPosterUrl;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    final agenda = widget.initialAgenda;
    final draft = widget.initialDraft;

    if (agenda != null) {
      _judulController.text = agenda.judul;
      _lokasiController.text = agenda.lokasi;
      _deskripsiController.text = agenda.deskripsi;
      final mulaiWita = agenda.mulaiWita;
      final selesaiWita = agenda.selesaiWita;
      _tanggal = DateTime(mulaiWita.year, mulaiWita.month, mulaiWita.day);
      _jamMulai = TimeOfDay(hour: mulaiWita.hour, minute: mulaiWita.minute);
      _jamSelesai =
          TimeOfDay(hour: selesaiWita.hour, minute: selesaiWita.minute);
      _existingPosterUrl = agenda.posterUrl;
      _lat = agenda.lat;
      _lng = agenda.lng;
    } else if (draft != null) {
      _judulController.text = draft.judul;
      _lokasiController.text = draft.lokasi;
      _deskripsiController.text = draft.deskripsi;
      if (draft.tanggalIso.isNotEmpty) {
        final parsed = DateTime.tryParse(draft.tanggalIso);
        if (parsed != null) {
          _tanggal = DateTime(parsed.year, parsed.month, parsed.day);
        }
      }
      _jamMulai = _parseTime(draft.jamMulai);
      _jamSelesai = _parseTime(draft.jamSelesai);
    }
  }

  static TimeOfDay? _parseTime(String raw) {
    if (!raw.contains(':')) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  @override
  void dispose() {
    _judulController.dispose();
    _lokasiController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _showPosterPickerSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil dari Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    await _pickAndCompressPoster(source);
  }

  Future<void> _pickAndCompressPoster(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked == null || !mounted) return;

    Uint8List bytes = await picked.readAsBytes();
    if (bytes.lengthInBytes > SupabaseOrmawaAgendaFormRepository.maxPosterBytes) {
      for (final quality in [85, 70, 50, 35]) {
        final compressed = await FlutterImageCompress.compressWithList(
          bytes,
          minWidth: 1280,
          minHeight: 1280,
          quality: quality,
          format: CompressFormat.jpeg,
        );
        bytes = compressed;
        if (bytes.lengthInBytes <= SupabaseOrmawaAgendaFormRepository.maxPosterBytes) {
          break;
        }
      }
      if (!mounted) return;
      if (bytes.lengthInBytes > SupabaseOrmawaAgendaFormRepository.maxPosterBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran poster masih melebihi 1 MB setelah kompresi.'),
          ),
        );
        return;
      }
      setState(() {
        _posterBytes = bytes;
        _posterExtension = 'jpg';
      });
      return;
    }

    final ext = picked.name.contains('.')
        ? picked.name.split('.').last.toLowerCase()
        : 'jpg';
    setState(() {
      _posterBytes = bytes;
      _posterExtension =
          (ext == 'png' || ext == 'webp' || ext == 'jpeg' || ext == 'jpg')
              ? ext
              : 'jpg';
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => _tanggal = picked);
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart
        ? (_jamMulai ?? const TimeOfDay(hour: 9, minute: 0))
        : (_jamSelesai ?? _jamMulai ?? const TimeOfDay(hour: 11, minute: 0));
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _jamMulai = picked;
        } else {
          _jamSelesai = picked;
        }
      });
    }
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return '--.--';
    return '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';
  }

  InputDecoration _inputDecoration(String hint) {
    const radius = BorderRadius.all(Radius.circular(14));
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.ftkBlue, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<OrmawaAgendaFormProvider>();
    final isEdit = widget.initialAgenda != null;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AgendaCurvedHeader(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white.withValues(alpha: 0.18),
                    foregroundColor: AppColors.white,
                  ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isEdit ? 'Ubah Agenda' : 'Tambah Agenda',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton(
                  onPressed: form.isSubmitting
                      ? null
                      : () async {
                          await context
                              .read<OrmawaAgendaFormProvider>()
                              .saveDraft(
                                judul: _judulController.text,
                                deskripsi: _deskripsiController.text,
                                tanggal: _tanggal,
                                jamMulai: _jamMulai,
                                jamSelesai: _jamSelesai,
                                lokasi: _lokasiController.text,
                              );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Draft agenda tersimpan lokal.'),
                            ),
                          );
                          Navigator.pop(context, true);
                        },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.white.withValues(alpha: 0.18),
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Simpan draft',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PosterPlaceholderBox(
                    posterBytes: _posterBytes,
                    existingPosterUrl: _existingPosterUrl,
                    onTap: _showPosterPickerSheet,
                  ),
                  const SizedBox(height: 20),
                  const _FieldLabel('Judul agenda'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _judulController,
                    decoration: _inputDecoration(
                      'Contoh: Pelatihan Software Teknik',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel('Tanggal'),
                            const SizedBox(height: 8),
                            _PickerField(
                              icon: Icons.calendar_today_outlined,
                              label: _tanggal == null
                                  ? 'Pilih tanggal'
                                  : AgendaWitaHelper.formatDateShort(_tanggal!),
                              onTap: _pickDate,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel('Mulai'),
                            const SizedBox(height: 8),
                            _PickerField(
                              icon: Icons.access_time_rounded,
                              label: _formatTime(_jamMulai),
                              onTap: () => _pickTime(isStart: true),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel('Selesai'),
                            const SizedBox(height: 8),
                            _PickerField(
                              icon: Icons.access_time_rounded,
                              label: _formatTime(_jamSelesai),
                              onTap: () => _pickTime(isStart: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Lokasi'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _lokasiController,
                          decoration: _inputDecoration('Nama tempat'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: IconButton(
                          tooltip: 'Pilih lokasi di peta',
                          onPressed: () async {
                            final result =
                                await Navigator.push<LocationPickerResult>(
                              context,
                              MaterialPageRoute<LocationPickerResult>(
                                builder: (_) => PilihLokasiScreen(
                                  initialLat: _lat,
                                  initialLng: _lng,
                                ),
                              ),
                            );
                            if (result == null || !mounted) return;
                            setState(() {
                              _lat = result.lat;
                              _lng = result.lng;
                            });
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.ftkBlue,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                    ],
                  ),
                  if (_lat != null && _lng != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Koordinat dipilih: ${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.ftkBlue,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const _FieldLabel('Deskripsi'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _deskripsiController,
                    maxLines: 4,
                    decoration: _inputDecoration(
                      'Jelaskan kegiatan, syarat, dan kontak panitia',
                    ),
                  ),
                  if (form.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      form.errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: form.isSubmitting
                      ? null
                      : () async {
                          final ok = await context
                              .read<OrmawaAgendaFormProvider>()
                              .submit(
                                agendaId: widget.initialAgenda?.id,
                                judul: _judulController.text,
                                deskripsi: _deskripsiController.text,
                                tanggal: _tanggal,
                                jamMulai: _jamMulai,
                                jamSelesai: _jamSelesai,
                                lokasi: _lokasiController.text,
                                lat: _lat,
                                lng: _lng,
                                posterBytes: _posterBytes,
                                posterExtension: _posterExtension,
                                existingPosterUrl: _existingPosterUrl,
                              );
                          if (!context.mounted || !ok) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Agenda berhasil disimpan.'),
                            ),
                          );
                          Navigator.pop(context, true);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ftkBlue,
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: form.isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Agenda',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterPlaceholderBox extends StatelessWidget {
  const _PosterPlaceholderBox({
    required this.onTap,
    this.posterBytes,
    this.existingPosterUrl,
  });

  final VoidCallback onTap;
  final Uint8List? posterBytes;
  final String? existingPosterUrl;

  @override
  Widget build(BuildContext context) {
    Widget? preview;
    if (posterBytes != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.memory(
          posterBytes!,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } else if (existingPosterUrl != null && existingPosterUrl!.isNotEmpty) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          existingPosterUrl!,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: preview != null
            ? const EdgeInsets.all(8)
            : const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: preview ??
            Column(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.sky,
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.ftkBlue,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tambah poster agenda',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dari kamera atau galeri · maks. 1 MB',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.ftkBlue),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
