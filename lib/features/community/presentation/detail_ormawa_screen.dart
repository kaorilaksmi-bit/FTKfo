import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../agenda/data/agenda.dart';
import '../../agenda/presentation/agenda_provider.dart';
import '../../agenda/presentation/agenda_wita_helper.dart';
import '../../agenda/presentation/detail_agenda_screen.dart';
import '../../agenda/presentation/ormawa_avatar.dart';
import '../data/community_ormawa.dart';
import 'community_provider.dart';

/// Argumen navigasi untuk membuka [DetailOrmawaScreen].
class DetailOrmawaArgs {
  const DetailOrmawaArgs({
    this.ormawa,
    this.ormawaId,
    this.ormawaNama,
    this.nowProvider,
  });

  final CommunityOrmawa? ormawa;
  final String? ormawaId;
  final String? ormawaNama;
  final DateTime Function()? nowProvider;
}

/// Layar Detail Ormawa yang menampilkan logo, deskripsi, kontak, serta daftar agenda aktif & `Selesai`.
class DetailOrmawaScreen extends StatefulWidget {
  const DetailOrmawaScreen({
    super.key,
    this.ormawa,
    this.ormawaId,
    this.ormawaNama,
    this.nowProvider,
  });

  final CommunityOrmawa? ormawa;
  final String? ormawaId;
  final String? ormawaNama;
  final DateTime Function()? nowProvider;

  @override
  State<DetailOrmawaScreen> createState() => _DetailOrmawaScreenState();
}

class _DetailOrmawaScreenState extends State<DetailOrmawaScreen> {
  static const List<String> _monthCaps = <String>[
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<CommunityProvider>();
      if (widget.ormawa == null && provider.ormawaList.isEmpty) {
        provider.loadOrmawa();
      }
    });
  }

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  CommunityOrmawa _resolveOrmawa(CommunityProvider provider) {
    if (widget.ormawa != null) {
      return provider.findOrmawa(
            id: widget.ormawa!.id,
            nama: widget.ormawa!.nama,
          ) ??
          widget.ormawa!;
    }
    return provider.findOrmawa(
          id: widget.ormawaId,
          nama: widget.ormawaNama,
        ) ??
        CommunityOrmawa(
          id: widget.ormawaId ?? '',
          nama: widget.ormawaNama ?? 'Ormawa FTK',
          deskripsi: '',
        );
  }

  List<Agenda> _agendasForOrmawa(
    CommunityOrmawa ormawa,
    List<Agenda> allAgendas,
  ) {
    final cleanId = ormawa.id.trim();
    final lowerName = ormawa.nama.trim().toLowerCase();
    return allAgendas.where((agenda) {
      if (cleanId.isNotEmpty && agenda.ormawaId == cleanId) return true;
      return (agenda.ormawaNama?.trim().toLowerCase() ?? '') == lowerName;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final communityProvider = context.watch<CommunityProvider>();
    final agendas = context.watch<AgendaProvider>().agendas;
    final ormawa = _resolveOrmawa(communityProvider);
    final now = _now;

    final ormawaAgendas = _agendasForOrmawa(ormawa, agendas);
    final activeAgendas = ormawaAgendas
        .where((agenda) => !agenda.isSelesaiAt(now))
        .toList()
      ..sort((a, b) => a.mulai.toUtc().compareTo(b.mulai.toUtc()));
    final pastAgendas = ormawaAgendas
        .where((agenda) => agenda.isSelesaiAt(now))
        .toList()
      ..sort((a, b) => b.mulai.toUtc().compareTo(a.mulai.toUtc()));

    final orderedAgendas = <Agenda>[...activeAgendas, ...pastAgendas];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTopHeader(context, ormawa),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ormawa.nama,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ormawa.deskripsi.trim().isNotEmpty
                        ? ormawa.deskripsi.trim()
                        : 'Belum ada deskripsi ormawa.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${activeAgendas.length} agenda mendatang',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.ftkBlue,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildContactCard(context, ormawa),
                  const SizedBox(height: 22),
                  Text(
                    'Agenda ${ormawa.nama}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (orderedAgendas.isEmpty)
                    _buildEmptyAgenda(context)
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: orderedAgendas.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final agenda = orderedAgendas[index];
                        final isSelesai = agenda.isSelesaiAt(now);
                        return _OrmawaAgendaTile(
                          agenda: agenda,
                          isSelesai: isSelesai,
                          monthLabel: _monthCaps[agenda.mulaiWita.month - 1],
                          onTap: isSelesai
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DetailAgendaScreen(
                                        agendaId: agenda.id,
                                        nowProvider: widget.nowProvider,
                                      ),
                                    ),
                                  );
                                },
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, CommunityOrmawa ormawa) {
    final topPadding = MediaQuery.paddingOf(context).top;
    const avatarRadius = 44.0;

    return SizedBox(
      height: topPadding + 130 + avatarRadius,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: topPadding + 130,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.ftkBlue, AppColors.darkBlue],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(16, topPadding + 12, 16, 0),
            alignment: Alignment.topLeft,
            child: Material(
              color: AppColors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).maybePop(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: OrmawaAvatar(
                nama: ormawa.nama,
                logoUrl: ormawa.logoUrl,
                updatedAt: ormawa.updatedAt,
                radius: avatarRadius,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, CommunityOrmawa ormawa) {
    final items = ormawa.contactItems;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sky.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.alternate_email_rounded,
                size: 18,
                color: AppColors.ftkBlue,
              ),
              const SizedBox(width: 8),
              Text(
                'Kontak',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text(
              'Kontak belum tersedia',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${items[i].label}: ',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Expanded(
                    child: Text(
                      items[i].value,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildEmptyAgenda(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Belum ada agenda untuk ormawa ini.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
      ),
    );
  }
}

class _OrmawaAgendaTile extends StatelessWidget {
  const _OrmawaAgendaTile({
    required this.agenda,
    required this.isSelesai,
    required this.monthLabel,
    this.onTap,
  });

  final Agenda agenda;
  final bool isSelesai;
  final String monthLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dayNumber = agenda.mulaiWita.day.toString().padLeft(2, '0');
    final timeRange = AgendaWitaHelper.formatTimeRangeDot(agenda);

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelesai
                  ? AppColors.border.withValues(alpha: 0.7)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isSelesai ? AppColors.sky : AppColors.ftkBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dayNumber,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: isSelesai
                                ? AppColors.textMuted
                                : AppColors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                    ),
                    Text(
                      monthLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isSelesai
                                ? AppColors.textMuted
                                : AppColors.sky,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: isSelesai
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (isSelesai)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sky,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Selesai',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      )
                    else
                      Text(
                        '$timeRange · ${agenda.lokasi}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                  ],
                ),
              ),
              if (!isSelesai) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
