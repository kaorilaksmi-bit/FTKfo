import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../data/agenda.dart';
import 'agenda_provider.dart';
import 'agenda_shared_widgets.dart';
import 'agenda_wita_helper.dart';
import 'cari_agenda_screen.dart';
import 'detail_agenda_screen.dart';

/// Layar Beranda mahasiswa (tamu) yang menampilkan agenda aktif terdekat dan 5 ormawa FTK.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({
    super.key,
    this.onOpenActivityList,
    this.nowProvider,
  });

  final VoidCallback? onOpenActivityList;
  final DateTime Function()? nowProvider;

  static const List<({String name, IconData icon})> _ormawaItems = [
    (name: 'BEM FTK', icon: Icons.account_balance_rounded),
    (name: 'HMJ TI', icon: Icons.computer_rounded),
    (name: 'HMJ TEK-IN', icon: Icons.precision_manufacturing_rounded),
    (name: 'Study Club', icon: Icons.menu_book_rounded),
    (name: 'POKJA', icon: Icons.groups_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    final now = (nowProvider ?? DateTime.now)();

    if (provider.status == AgendaStatus.loading && provider.agendas.isEmpty) {
      return Column(
        children: [
          _buildHeader(context),
          const Expanded(
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (provider.status == AgendaStatus.gagal && provider.agendas.isEmpty) {
      return Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: AgendaErrorState(
              message: provider.errorMessage ?? 'Gagal memuat agenda.',
              onRetry: provider.retry,
            ),
          ),
        ],
      );
    }

    final activeList = AgendaWitaHelper.activeAgendas(provider.agendas, now);

    return RefreshIndicator(
      onRefresh: provider.loadAgendas,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _buildHeader(context),
          if (provider.isFromCache) const AgendaOfflineBanner(),
          const SizedBox(height: 20),
          _buildSectionHeader(
            context,
            title: 'Agenda terdekat',
            actionLabel: onOpenActivityList != null ? 'Lihat semua' : null,
            onAction: onOpenActivityList,
          ),
          const SizedBox(height: 12),
          if (activeList.isEmpty)
            _buildEmptyActiveCard(context)
          else
            SizedBox(
              height: 224,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: activeList.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) => _NearestAgendaCard(
                  agenda: activeList[index],
                  nowProvider: nowProvider,
                ),
              ),
            ),
          const SizedBox(height: 24),
          _buildSectionHeader(
            context,
            title: 'Ormawa FTK',
            actionLabel: 'Semua',
            onAction: () {
              // TODO(T13): Arahkan ke tab/layar Community (daftar 5 ormawa).
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _ormawaItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final item = _ormawaItems[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    // TODO(T13): Buka Detail Ormawa untuk item terpilih.
                  },
                  child: SizedBox(
                    width: 68,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.sky,
                          child: Icon(
                            item.icon,
                            color: AppColors.ftkBlue,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _buildReminderInfoCard(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AgendaCurvedHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat datang di FTKfo',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pantau agenda resmi 5 ormawa FTK Undiksha dalam satu kalender.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.sky,
                ),
          ),
          const SizedBox(height: 16),
            Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CariAgendaScreen(
                      nowProvider: nowProvider,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cari agenda atau ormawa',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyActiveCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_available_rounded,
            color: AppColors.ftkBlue,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Belum ada agenda aktif terdekat saat ini.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderInfoCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.ftkBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tekan Tertarik, dapat pengingat',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Simpan agenda favorit dan dapatkan pengingat otomatis H-1 & 1 jam sebelum acara.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NearestAgendaCard extends StatelessWidget {
  const _NearestAgendaCard({
    required this.agenda,
    this.nowProvider,
  });

  final Agenda agenda;
  final DateTime Function()? nowProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DetailAgendaScreen(
                agendaId: agenda.id,
                nowProvider: nowProvider,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AgendaPosterImage(
              posterLocalPath: agenda.posterLocalPath,
              posterUrl: agenda.posterUrl,
              width: 248,
              height: 108,
              borderRadius: 15,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agenda.ormawaNama ?? 'Ormawa FTK',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.ftkBlue,
                          fontWeight: FontWeight.w700,
                        ),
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
                  const SizedBox(height: 6),
                  Text(
                    '${AgendaWitaHelper.formatDateShort(agenda.mulai)} • '
                    '${AgendaWitaHelper.formatTimeRange(agenda)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
