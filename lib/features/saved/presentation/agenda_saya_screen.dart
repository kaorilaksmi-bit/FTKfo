import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../agenda/data/agenda.dart';
import '../../agenda/presentation/agenda_shared_widgets.dart';
import '../../agenda/presentation/detail_agenda_screen.dart';
import 'saved_provider.dart';

/// Layar `Agenda Saya` yang menampilkan salinan agenda tersimpan di HP (tetap terbaca offline).
class AgendaSayaScreen extends StatefulWidget {
  const AgendaSayaScreen({
    super.key,
    this.nowProvider,
  });

  final DateTime Function()? nowProvider;

  @override
  State<AgendaSayaScreen> createState() => _AgendaSayaScreenState();
}

class _AgendaSayaScreenState extends State<AgendaSayaScreen> {
  static const List<String> _dayNames = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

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
      context.read<SavedProvider>().loadSavedAndCounts();
    });
  }

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  Future<void> _handleUnsave(BuildContext context, Agenda agenda) async {
    final provider = context.read<SavedProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await provider.toggleTertarik(agenda, now: _now);
    if (!mounted) return;

    if (!success) {
      final msg = provider.errorMessage ??
          'Butuh internet untuk mengubah status Tertarik.';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SavedProvider>();
    final items = provider.savedAgendas;
    final now = _now;

    return Column(
      children: [
        _buildHeader(context),
        if (provider.isOffline) const AgendaOfflineBanner(),
        Expanded(
          child: _buildBody(context, provider, items, now),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AgendaCurvedHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Agenda Saya',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.smartphone_rounded,
                size: 16,
                color: AppColors.sky,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tersimpan di HP · tetap bisa dibuka offline',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.sky,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SavedProvider provider,
    List<Agenda> items,
    DateTime now,
  ) {
    if (provider.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadSavedAndCounts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 64),
            Icon(
              Icons.star_border_rounded,
              size: 56,
              color: AppColors.textMuted.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada agenda tersimpan',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tekan tombol Tertarik pada detail agenda untuk menyimpannya di sini.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadSavedAndCounts,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final agenda = items[index];
          final wita = agenda.mulaiWita;
          final dayName = _dayNames[wita.weekday - 1];
          final monthName = _monthCaps[wita.month - 1];
          final timeDot =
              '${wita.hour.toString().padLeft(2, '0')}.${wita.minute.toString().padLeft(2, '0')} WITA';
          final isSelesai = agenda.isSelesaiAt(now);
          final isBusy = provider.isToggling(agenda.id);

          return _SavedAgendaCard(
            agenda: agenda,
            dayNumber: wita.day.toString().padLeft(2, '0'),
            monthLabel: monthName,
            subtitle: '$dayName · $timeDot · ${agenda.lokasi}',
            isSelesai: isSelesai,
            isOffline: provider.isOffline,
            isBusy: isBusy,
            onTapCard: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DetailAgendaScreen(
                    agendaId: agenda.id,
                    initialAgenda: agenda,
                    nowProvider: widget.nowProvider,
                  ),
                ),
              );
            },
            onTapStar: () => _handleUnsave(context, agenda),
          );
        },
      ),
    );
  }
}

class _SavedAgendaCard extends StatelessWidget {
  const _SavedAgendaCard({
    required this.agenda,
    required this.dayNumber,
    required this.monthLabel,
    required this.subtitle,
    required this.isSelesai,
    required this.isOffline,
    required this.isBusy,
    required this.onTapCard,
    required this.onTapStar,
  });

  final Agenda agenda;
  final String dayNumber;
  final String monthLabel;
  final String subtitle;
  final bool isSelesai;
  final bool isOffline;
  final bool isBusy;
  final VoidCallback onTapCard;
  final VoidCallback onTapStar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTapCard,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 68,
                decoration: BoxDecoration(
                  gradient: isSelesai
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.ftkBlue, AppColors.darkBlue],
                        ),
                  color: isSelesai ? AppColors.sky : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dayNumber,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isSelesai
                                ? AppColors.textMuted
                                : AppColors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                    ),
                    const SizedBox(height: 2),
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
                      (agenda.ormawaNama ?? 'Ormawa FTK').toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.ftkBlue,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                    ),
                    const SizedBox(height: 2),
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
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                    ),
                    if (isSelesai) ...[
                      const SizedBox(height: 6),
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
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: isOffline
                    ? 'Butuh internet untuk membatalkan Tertarik'
                    : 'Batalkan Tertarik',
                onPressed: (isBusy || isOffline) ? null : onTapStar,
                style: IconButton.styleFrom(
                  backgroundColor: isOffline
                      ? AppColors.sky
                      : AppColors.ftkBlue,
                  disabledBackgroundColor: AppColors.sky,
                  foregroundColor: AppColors.white,
                  disabledForegroundColor: AppColors.textMuted,
                  minimumSize: const Size(40, 40),
                ),
                icon: isBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.ftkBlue,
                        ),
                      )
                    : const Icon(Icons.star_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
