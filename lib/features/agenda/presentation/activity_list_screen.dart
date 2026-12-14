import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';
import '../data/agenda.dart';
import 'agenda_provider.dart';
import 'agenda_shared_widgets.dart';
import 'agenda_wita_helper.dart';
import 'detail_agenda_screen.dart';

/// Layar Activity List berisi kalender bulanan WITA dan daftar agenda per tanggal terpilih.
class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({
    super.key,
    this.onBackToBeranda,
    this.nowProvider,
  });

  final VoidCallback? onBackToBeranda;
  final DateTime Function()? nowProvider;

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final nowWita = AgendaWitaHelper.toWitaDay(_now());
    _focusedDay = nowWita;
    _selectedDay = nowWita;
  }

  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    final now = _now();

    return Column(
      children: [
        _buildHeader(context),
        if (provider.isFromCache) const AgendaOfflineBanner(),
        Expanded(
          child: _buildBody(context, provider, now),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AgendaCurvedHeader(
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali ke Beranda',
            onPressed: widget.onBackToBeranda ??
                () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Activity List',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'Kalender agenda ormawa (WITA)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.sky,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AgendaProvider provider,
    DateTime now,
  ) {
    if (provider.status == AgendaStatus.loading && provider.agendas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == AgendaStatus.gagal && provider.agendas.isEmpty) {
      return AgendaErrorState(
        message: provider.errorMessage ?? 'Gagal memuat agenda.',
        onRetry: provider.retry,
      );
    }

    final agendasForDay = AgendaWitaHelper.agendasOnWitaDate(
      provider.agendas,
      _selectedDay,
    );

    return RefreshIndicator(
      onRefresh: provider.loadAgendas,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.only(bottom: 8),
            child: TableCalendar<Agenda>(
              firstDay: DateTime(2024, 1, 1),
              lastDay: DateTime(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
              eventLoader: (day) => AgendaWitaHelper.agendasOnWitaDate(
                provider.agendas,
                day,
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle:
                    Theme.of(context).textTheme.titleSmall!.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
              ),
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppColors.sky,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(
                  color: AppColors.ftkBlue,
                  fontWeight: FontWeight.w700,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppColors.ftkBlue,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppColors.darkBlue,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 3,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Agenda tanggal ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          if (agendasForDay.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.sky,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Tidak ada agenda pada tanggal ini.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            )
          else
            ...agendasForDay.map(
              (agenda) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ActivityAgendaCard(
                  agenda: agenda,
                  isSelesai: agenda.isSelesaiAt(now),
                  nowProvider: widget.nowProvider,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityAgendaCard extends StatelessWidget {
  const _ActivityAgendaCard({
    required this.agenda,
    required this.isSelesai,
    this.nowProvider,
  });

  final Agenda agenda;
  final bool isSelesai;
  final DateTime Function()? nowProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                            AgendaWitaHelper.formatTimeRange(agenda),
                            style:
                                Theme.of(context).textTheme.labelSmall?.copyWith(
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
