import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../saved/presentation/saved_provider.dart';
import '../data/agenda.dart';
import 'agenda_provider.dart';
import 'agenda_shared_widgets.dart';
import 'agenda_wita_helper.dart';

/// Fungsi pembuka tautan eksternal untuk peta agar dapat diuji di unit/widget test.
typedef ExternalUrlLauncher = Future<bool> Function(
  Uri uri, {
  LaunchMode mode,
});

/// Layanan pembuka peta eksternal (`geo:` dengan fallback web OpenStreetMap).
class ExternalMapOpener {
  ExternalMapOpener._();

  /// Membuka koordinat pada aplikasi peta eksternal, lalu fallback ke web OpenStreetMap.
  static Future<bool> open({
    required double lat,
    required double lng,
    Future<bool> Function(Uri uri)? canLaunch,
    ExternalUrlLauncher? launcher,
  }) async {
    final checkCanLaunch = canLaunch ?? canLaunchUrl;
    final launch = launcher ??
        (Uri uri, {LaunchMode mode = LaunchMode.externalApplication}) =>
            launchUrl(uri, mode: mode);

    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng');
    try {
      if (await checkCanLaunch(geoUri)) {
        final opened = await launch(
          geoUri,
          mode: LaunchMode.externalApplication,
        );
        if (opened) return true;
      }
    } catch (_) {
      // Lanjutkan ke fallback tautan web OpenStreetMap.
    }

    final osmUri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng',
    );
    try {
      return await launch(osmUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

/// Layar Detail Agenda yang membaca data agenda berdasarkan [agendaId] dari [AgendaProvider].
class DetailAgendaScreen extends StatelessWidget {
  const DetailAgendaScreen({
    super.key,
    required this.agendaId,
    this.initialAgenda,
    this.nowProvider,
    this.mapOpener,
    this.mapPreviewBuilder,
  });

  final String agendaId;
  final Agenda? initialAgenda;
  final DateTime Function()? nowProvider;
  final Future<bool> Function(double lat, double lng)? mapOpener;
  final Widget Function(double lat, double lng)? mapPreviewBuilder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    SavedProvider? savedProvider;
    try {
      savedProvider = context.watch<SavedProvider>();
    } on ProviderNotFoundException {
      savedProvider = null;
    }
    final agenda = _findAgenda(provider.agendas) ??
        savedProvider?.findById(agendaId) ??
        initialAgenda;

    if (agenda == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(title: const Text('Detail Agenda')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.event_busy_rounded,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 12),
                Text(
                  'Agenda tidak ditemukan atau sudah dihapus.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final now = (nowProvider ?? DateTime.now)();
    final isSelesai = agenda.isSelesaiAt(now);
    final hasCoordinates = agenda.lat != null && agenda.lng != null;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderWithPoster(context, agenda),
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sky,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  agenda.ormawaNama ?? 'Ormawa FTK',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: AppColors.ftkBlue,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                              if (isSelesai) ...[
                                const SizedBox(width: 8),
                                const AgendaSelesaiBadge(),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            agenda.judul,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            icon: Icons.calendar_today_rounded,
                            text: AgendaWitaHelper.formatDateFull(agenda.mulai),
                          ),
                          const SizedBox(height: 10),
                          _InfoRow(
                            icon: Icons.access_time_rounded,
                            text: AgendaWitaHelper.formatTimeRangeDot(agenda),
                          ),
                          const SizedBox(height: 10),
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            text: agenda.lokasi,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Tentang kegiatan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            agenda.deskripsi.trim().isEmpty
                                ? 'Belum ada deskripsi kegiatan.'
                                : agenda.deskripsi,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.5,
                                ),
                          ),
                          if (hasCoordinates) ...[
                            const SizedBox(height: 22),
                            Text(
                              'Lokasi peta',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            _buildMapSection(
                              context,
                              lat: agenda.lat!,
                              lng: agenda.lng!,
                              isOffline: provider.isFromCache,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomBar(
            context,
            agenda: agenda,
            isSelesai: isSelesai,
            savedProvider: savedProvider,
            now: now,
          ),
        ],
      ),
    );
  }

  Agenda? _findAgenda(List<Agenda> agendas) {
    for (final item in agendas) {
      if (item.id == agendaId) return item;
    }
    return null;
  }

  Widget _buildHeaderWithPoster(BuildContext context, Agenda agenda) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ftkBlue, AppColors.darkBlue],
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Kembali',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Detail Agenda',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: AgendaPosterImage(
              posterLocalPath: agenda.posterLocalPath,
              posterUrl: agenda.posterUrl,
              width: double.infinity,
              height: 200,
              borderRadius: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(
    BuildContext context, {
    required double lat,
    required double lng,
    required bool isOffline,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 180,
            child: isOffline
                ? _OfflineMapPlaceholder(lat: lat, lng: lng)
                : (mapPreviewBuilder?.call(lat, lng) ??
                    _ReadOnlyOsmPreview(lat: lat, lng: lng)),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _handleOpenExternalMap(context, lat, lng),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Buka peta'),
        ),
      ],
    );
  }

  Future<void> _handleOpenExternalMap(
    BuildContext context,
    double lat,
    double lng,
  ) async {
    final opener = mapOpener ??
        (double latitude, double longitude) => ExternalMapOpener.open(
              lat: latitude,
              lng: longitude,
            );
    final success = await opener(lat, lng);
    if (!context.mounted || success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Gagal membuka aplikasi peta eksternal.'),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context, {
    required Agenda agenda,
    required bool isSelesai,
    required SavedProvider? savedProvider,
    required DateTime now,
  }) {
    final count = savedProvider?.countFor(agenda.id) ?? 0;
    final isSaved = savedProvider?.isSaved(agenda.id) ?? false;
    final isOffline = savedProvider?.isOffline ?? false;
    final isBusy = savedProvider?.isToggling(agenda.id) ?? false;
    final blockedBySelesai = isSelesai && !isSaved;
    final canTap =
        savedProvider != null && !isBusy && !isOffline && !blockedBySelesai;

    final String helperText;
    if (isOffline) {
      helperText = 'Butuh internet untuk menandai Tertarik';
    } else if (blockedBySelesai) {
      helperText = 'Agenda sudah selesai';
    } else if (isSaved) {
      helperText = 'Tersimpan di Agenda Saya';
    } else {
      helperText = 'Simpan ke Agenda Saya';
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count orang tertarik',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  helperText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 144,
            child: FilledButton.icon(
              onPressed: canTap
                  ? () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ok = await savedProvider.toggleTertarik(
                        agenda,
                        now: now,
                      );
                      if (!context.mounted) return;
                      if (!ok && savedProvider.errorMessage != null) {
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(savedProvider.errorMessage!),
                            ),
                          );
                      }
                    }
                  : null,
              icon: isBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Icon(
                      isSaved
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                    ),
              label: Text(isSaved ? 'Tersimpan' : 'Tertarik'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.ftkBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
          ),
        ),
      ],
    );
  }
}

class _OfflineMapPlaceholder extends StatelessWidget {
  const _OfflineMapPlaceholder({
    required this.lat,
    required this.lng,
  });

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.sky,
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppColors.darkBlue,
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            'Peta butuh internet',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Koordinat: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyOsmPreview extends StatelessWidget {
  const _ReadOnlyOsmPreview({
    required this.lat,
    required this.lng,
  });

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(lat, lng);
    return AbsorbPointer(
      child: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 16,
          interactionOptions: InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.ftkfo.app',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_pin,
                  color: AppColors.ftkBlue,
                  size: 38,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
