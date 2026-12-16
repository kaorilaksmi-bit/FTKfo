import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/agenda.dart';
import 'agenda_wita_helper.dart';

/// Header biru melengkung di bagian atas layar tamu agenda.
class AgendaCurvedHeader extends StatelessWidget {
  const AgendaCurvedHeader({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ftkBlue, AppColors.darkBlue],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 16,
        20,
        22,
      ),
      child: child,
    );
  }
}

/// Banner penanda mode offline ketika data dibaca dari cache SQLite.
class AgendaOfflineBanner extends StatelessWidget {
  const AgendaOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: AppColors.darkBlue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mode offline — menampilkan agenda dari cache lokal.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan gagal memuat agenda beserta tombol coba lagi.
class AgendaErrorState extends StatelessWidget {
  const AgendaErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menampilkan poster agenda dari file lokal offline atau URL jaringan.
class AgendaPosterImage extends StatelessWidget {
  const AgendaPosterImage({
    super.key,
    this.posterLocalPath,
    this.posterUrl,
    this.width,
    this.height,
    this.borderRadius = 12,
  });

  final String? posterLocalPath;
  final String? posterUrl;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = posterUrl?.trim();
    final hasUrl = trimmedUrl != null && trimmedUrl.isNotEmpty;
    final networkFallback = hasUrl
        ? Image.network(
            trimmedUrl,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildPlaceholder(),
          )
        : _buildPlaceholder();

    Widget content = networkFallback;

    final localPath = posterLocalPath?.trim();
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (file.existsSync()) {
        content = Image.file(
          file,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => networkFallback,
        );
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: content,
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.sky,
      alignment: Alignment.center,
      child: const Icon(
        Icons.event_note_rounded,
        color: AppColors.ftkBlue,
        size: 32,
      ),
    );
  }
}

/// Badge status `Selesai` untuk agenda yang sudah melewati jam selesai WITA.
class AgendaSelesaiBadge extends StatelessWidget {
  const AgendaSelesaiBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Selesai',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.darkBlue,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// Placeholder ikon bintang `Tertarik` dalam kondisi nonaktif hingga T14.
class AgendaStarPlaceholderButton extends StatelessWidget {
  const AgendaStarPlaceholderButton({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(T14): Hubungkan ikon bintang Tertarik dengan toggle_tertarik & Agenda Saya.
    return const IconButton(
      onPressed: null,
      tooltip: 'Tertarik (segera hadir)',
      icon: Icon(
        Icons.star_border_rounded,
        color: AppColors.border,
      ),
    );
  }
}

/// Kartu daftar agenda vertikal yang dipakai ulang pada Activity List dan Cari Agenda.
class AgendaListCard extends StatelessWidget {
  const AgendaListCard({
    super.key,
    required this.agenda,
    required this.isSelesai,
    required this.onTap,
    this.showDate = false,
  });

  final Agenda agenda;
  final bool isSelesai;
  final VoidCallback onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final timeLabel = showDate
        ? '${AgendaWitaHelper.formatDateShort(agenda.mulai)} • '
            '${AgendaWitaHelper.formatTimeRange(agenda)}'
        : AgendaWitaHelper.formatTimeRange(agenda);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AgendaPosterImage(
                posterLocalPath: agenda.posterLocalPath,
                posterUrl: agenda.posterUrl,
                width: 68,
                height: 68,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            timeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.ftkBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        if (isSelesai) const AgendaSelesaiBadge(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      agenda.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${agenda.ormawaNama ?? 'Ormawa FTK'} • ${agenda.lokasi}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                  ],
                ),
              ),
              const AgendaStarPlaceholderButton(),
            ],
          ),
        ),
      ),
    );
  }
}
