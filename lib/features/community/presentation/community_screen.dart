import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../agenda/data/agenda.dart';
import '../../agenda/presentation/agenda_provider.dart';
import '../../agenda/presentation/agenda_shared_widgets.dart';
import '../../agenda/presentation/ormawa_avatar.dart';
import '../data/community_ormawa.dart';
import 'community_provider.dart';
import 'detail_ormawa_screen.dart';

/// Layar Community yang menampilkan 5 ormawa FTK Undiksha beserta pencarian nama.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    this.nowProvider,
  });

  final DateTime Function()? nowProvider;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CommunityProvider>().loadOrmawa();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  int _upcomingCountFor(CommunityOrmawa ormawa, List<Agenda> agendas, DateTime now) {
    final cleanId = ormawa.id.trim();
    final lowerName = ormawa.nama.trim().toLowerCase();
    return agendas.where((agenda) {
      if (agenda.isSelesaiAt(now)) return false;
      if (cleanId.isNotEmpty && agenda.ormawaId == cleanId) return true;
      return (agenda.ormawaNama?.trim().toLowerCase() ?? '') == lowerName;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final communityProvider = context.watch<CommunityProvider>();
    final agendas = context.watch<AgendaProvider>().agendas;
    final now = _now;

    return Column(
      children: [
        _buildHeader(context, communityProvider),
        Expanded(
          child: _buildBody(context, communityProvider, agendas, now),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, CommunityProvider provider) {
    return AgendaCurvedHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fakultas Teknik dan Kejuruan',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.sky,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Community',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari ormawa',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.ftkBlue,
                ),
                suffixIcon: provider.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textMuted,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CommunityProvider provider,
    List<Agenda> agendas,
    DateTime now,
  ) {
    if (provider.status == CommunityStatus.loading &&
        provider.ormawaList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == CommunityStatus.gagal) {
      return _CommunityErrorState(
        message: provider.errorMessage ??
            'Gagal memuat daftar ormawa. Periksa koneksi internet Anda.',
        onRetry: provider.retry,
      );
    }

    final items = provider.filteredOrmawa;

    return Column(
      children: [
        if (provider.isFromCache) const AgendaOfflineBanner(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: provider.loadOrmawa,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 48),
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: AppColors.textMuted.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ormawa tidak ditemukan',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Coba kata kunci lain untuk mencari ormawa FTK.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ormawa = items[index];
                      final upcomingCount =
                          _upcomingCountFor(ormawa, agendas, now);
                      return _OrmawaCard(
                        ormawa: ormawa,
                        upcomingCount: upcomingCount,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.detailOrmawa,
                            arguments: DetailOrmawaArgs(
                              ormawa: ormawa,
                              nowProvider: widget.nowProvider,
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _OrmawaCard extends StatelessWidget {
  const _OrmawaCard({
    required this.ormawa,
    required this.upcomingCount,
    required this.onTap,
  });

  final CommunityOrmawa ormawa;
  final int upcomingCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shortDesc = ormawa.deskripsi.trim().isNotEmpty
        ? ormawa.deskripsi.trim()
        : 'Organisasi mahasiswa FTK Undiksha';

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              OrmawaAvatar(
                nama: ormawa.nama,
                logoUrl: ormawa.logoUrl,
                updatedAt: ormawa.updatedAt,
                radius: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ormawa.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shortDesc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$upcomingCount agenda mendatang',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.ftkBlue,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunityErrorState extends StatelessWidget {
  const _CommunityErrorState({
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
              Icons.wifi_off_rounded,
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
              label: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }
}
