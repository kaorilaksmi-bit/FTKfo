import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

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
    Widget content = _buildPlaceholder();

    final localPath = posterLocalPath;
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (file.existsSync()) {
        content = Image.file(
          file,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        );
      }
    } else if (posterUrl != null && posterUrl!.isNotEmpty) {
      content = Image.network(
        posterUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(),
      );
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
