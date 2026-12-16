import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../agenda/presentation/agenda_shared_widgets.dart';
import '../../agenda/presentation/agenda_wita_helper.dart';
import '../../auth/presentation/auth_provider.dart';
import '../form/agenda_draft.dart';
import '../form/agenda_draft_store.dart';
import '../form/form_agenda_screen.dart';
import 'ormawa_agenda_item.dart';
import 'ormawa_dashboard_provider.dart';
import 'ormawa_dashboard_repository.dart';

/// Layar Dashboard Ormawa (`T09`, `T10`, `T11`) sesuai desain `11 Dashboard Ormawa.png`.
class OrmawaDashboardScreen extends StatelessWidget {
  const OrmawaDashboardScreen({
    super.key,
    this.repository,
  });

  final OrmawaDashboardRepository? repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrmawaDashboardProvider>(
      create: (_) => OrmawaDashboardProvider(
        repository ?? SupabaseOrmawaDashboardRepository(),
        draftStore: SqliteAgendaDraftStore(),
      )..loadDashboard(),
      child: const _OrmawaDashboardView(),
    );
  }
}

class _OrmawaDashboardView extends StatelessWidget {
  const _OrmawaDashboardView();

  Future<void> _confirmAndDelete(
    BuildContext context,
    OrmawaAgendaItem item,
  ) async {
    final isSelesai = item.agenda.isSelesaiAt(DateTime.now());
    final message = isSelesai
        ? 'Yakin ingin menghapus "${item.agenda.judul}"?\n\n'
            'Agenda ini juga akan hilang dari Agenda Saya pengunjung.'
        : 'Yakin ingin menghapus "${item.agenda.judul}"?';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Agenda'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final provider = context.read<OrmawaDashboardProvider>();
    final ok = await provider.deleteAgenda(item);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Agenda berhasil dihapus.'
              : (provider.errorMessage ?? 'Gagal menghapus agenda.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<OrmawaDashboardProvider>();
    final auth = context.watch<AuthProvider>();
    final now = DateTime.now();

    final activeCount = dashboard.agendas
        .where((item) => !item.agenda.isSelesaiAt(now))
        .length;
    final selesaiCount = dashboard.agendas
        .where((item) => item.agenda.isSelesaiAt(now))
        .length;
    final totalTertarik = dashboard.agendas
        .fold<int>(0, (sum, item) => sum + item.tertarikCount);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _DashboardHeaderWithStats(
            ormawaNama: dashboard.ormawaNama,
            logoUrl: dashboard.logoUrl,
            activeCount: activeCount,
            totalTertarik: totalTertarik,
            selesaiCount: selesaiCount,
            isAuthLoading: auth.isLoading,
            onProfileTap: () async {
              await Navigator.pushNamed(context, AppRoutes.ormawaProfile);
              if (!context.mounted) return;
              context
                  .read<OrmawaDashboardProvider>()
                  .loadDashboard(silent: true);
            },
            onLogoutTap: () async {
              final ok = await context.read<AuthProvider>().signOut();
              if (!context.mounted || !ok) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.welcome,
                (_) => false,
              );
            },
          ),
          Expanded(
            child: _buildBody(context, dashboard, now),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute<bool>(
                        builder: (_) => const FormAgendaScreen(),
                      ),
                    );
                    if (changed == true && context.mounted) {
                      context.read<OrmawaDashboardProvider>().loadDashboard();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ftkBlue,
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Tambah Agenda',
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

  Widget _buildBody(
    BuildContext context,
    OrmawaDashboardProvider dashboard,
    DateTime now,
  ) {
    switch (dashboard.status) {
      case OrmawaDashboardStatus.initial:
      case OrmawaDashboardStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case OrmawaDashboardStatus.gagal:
        return AgendaErrorState(
          message: dashboard.errorMessage ?? 'Gagal memuat agenda ormawa.',
          onRetry: dashboard.retry,
        );
      case OrmawaDashboardStatus.kosong:
        return RefreshIndicator(
          onRefresh: dashboard.loadDashboard,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              if (dashboard.draft != null) ...[
                _LanjutkanDraftCard(
                  draft: dashboard.draft!,
                  onTap: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute<bool>(
                        builder: (_) => FormAgendaScreen(
                          initialDraft: dashboard.draft,
                        ),
                      ),
                    );
                    if (changed == true && context.mounted) {
                      context.read<OrmawaDashboardProvider>().loadDashboard();
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Agenda saya',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.35,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_note_outlined,
                        size: 52,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Belum ada agenda',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      case OrmawaDashboardStatus.data:
        return RefreshIndicator(
          onRefresh: dashboard.loadDashboard,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            itemCount: dashboard.agendas.length + 1,
            separatorBuilder: (_, index) =>
                SizedBox(height: index == 0 ? 12 : 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (dashboard.draft != null) ...[
                      _LanjutkanDraftCard(
                        draft: dashboard.draft!,
                        onTap: () async {
                          final changed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute<bool>(
                              builder: (_) => FormAgendaScreen(
                                initialDraft: dashboard.draft,
                              ),
                            ),
                          );
                          if (changed == true && context.mounted) {
                            context
                                .read<OrmawaDashboardProvider>()
                                .loadDashboard();
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Agenda saya',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                );
              }
              final item = dashboard.agendas[index - 1];
              final isSelesai = item.agenda.isSelesaiAt(now);
              return _OrmawaAgendaCard(
                item: item,
                isSelesai: isSelesai,
                onTap: () async {
                  final changed = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute<bool>(
                      builder: (_) => FormAgendaScreen(
                        initialAgenda: item.agenda,
                      ),
                    ),
                  );
                  if (changed == true && context.mounted) {
                    context.read<OrmawaDashboardProvider>().loadDashboard();
                  }
                },
                onDeleteTap: () => _confirmAndDelete(context, item),
              );
            },
          ),
        );
    }
  }
}

class _DashboardHeaderWithStats extends StatelessWidget {
  const _DashboardHeaderWithStats({
    required this.ormawaNama,
    required this.logoUrl,
    required this.activeCount,
    required this.totalTertarik,
    required this.selesaiCount,
    required this.isAuthLoading,
    required this.onProfileTap,
    required this.onLogoutTap,
  });

  final String? ormawaNama;
  final String? logoUrl;
  final int activeCount;
  final int totalTertarik;
  final int selesaiCount;
  final bool isAuthLoading;
  final VoidCallback onProfileTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 44),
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
          padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 64),
          child: Row(
            children: [
              GestureDetector(
                onTap: onProfileTap,
                child: Tooltip(
                  message: 'Profil Ormawa',
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.white,
                    backgroundImage: logoUrl != null && logoUrl!.isNotEmpty
                        ? NetworkImage(logoUrl!)
                        : null,
                    child: logoUrl == null || logoUrl!.isEmpty
                        ? Text(
                            _initials(ormawaNama),
                            style: const TextStyle(
                              color: AppColors.ftkBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard ormawa',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.sky,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ormawaNama ?? 'Memuat...',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Keluar',
                onPressed: isAuthLoading ? null : onLogoutTap,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.white.withValues(alpha: 0.18),
                  foregroundColor: AppColors.white,
                ),
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 0,
          child: Row(
            children: [
              Expanded(
                child: _StatCard(
                  value: '$activeCount',
                  label: 'Agenda aktif',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  value: '$totalTertarik',
                  label: 'Tertarik',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  value: '$selesaiCount',
                  label: 'Selesai',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return 'OR';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(0, 2))
          .toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBlue.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.ftkBlue,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _OrmawaAgendaCard extends StatelessWidget {
  const _OrmawaAgendaCard({
    required this.item,
    required this.isSelesai,
    required this.onTap,
    required this.onDeleteTap,
  });

  final OrmawaAgendaItem item;
  final bool isSelesai;
  final VoidCallback onTap;
  final VoidCallback onDeleteTap;

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  @override
  Widget build(BuildContext context) {
    final agenda = item.agenda;
    final wita = agenda.mulaiWita;
    final dayStr = wita.day.toString().padLeft(2, '0');
    final monthStr = _months[wita.month - 1];
    final timeStr = AgendaWitaHelper.formatTimeRangeDot(agenda);

    if (isSelesai) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.sky,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayStr,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    monthStr,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    agenda.judul,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Selesai · ${item.tertarikCount} tertarik',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _CardActionButton(
              icon: Icons.delete_outline_rounded,
              color: AppColors.textMuted,
              tooltip: 'Hapus',
              onTap: onDeleteTap,
            ),
          ],
        ),
      );
    }

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkBlue.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 76,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.ftkBlue, AppColors.darkBlue],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayStr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      monthStr,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.sky,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      agenda.judul,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$timeStr · ${agenda.lokasi}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_border_rounded,
                            size: 15,
                            color: AppColors.ftkBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.tertarikCount} tertarik',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.ftkBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  _CardActionButton(
                    icon: Icons.edit_outlined,
                    color: AppColors.ftkBlue,
                    tooltip: 'Edit',
                    onTap: onTap,
                  ),
                  const SizedBox(height: 8),
                  _CardActionButton(
                    icon: Icons.delete_outline_rounded,
                    color: AppColors.textMuted,
                    tooltip: 'Hapus',
                    onTap: onDeleteTap,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanjutkanDraftCard extends StatelessWidget {
  const _LanjutkanDraftCard({
    required this.draft,
    required this.onTap,
  });

  final AgendaDraft draft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sky,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ftkBlue.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.ftkBlue,
                child: Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lanjutkan draft',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.ftkBlue,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      draft.judul.isNotEmpty
                          ? draft.judul
                          : 'Draft agenda belum berjudul',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.ftkBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  const _CardActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.sky,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
