import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import 'agenda_filter.dart';
import 'agenda_provider.dart';
import 'agenda_shared_widgets.dart';
import 'agenda_wita_helper.dart';
import 'detail_agenda_screen.dart';

/// Layar Cari dan Filter Agenda berdasarkan judul, ormawa, dan rentang tanggal WITA.
class CariAgendaScreen extends StatefulWidget {
  const CariAgendaScreen({
    super.key,
    this.nowProvider,
  });

  final DateTime Function()? nowProvider;

  @override
  State<CariAgendaScreen> createState() => _CariAgendaScreenState();
}

class _CariAgendaScreenState extends State<CariAgendaScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedOrmawa;
  AgendaDateFilterType _dateFilter = AgendaDateFilterType.semua;
  DateTime? _selectedWitaDate;
  bool _isOrmawaExpanded = true;
  bool _isTanggalExpanded = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedOrmawa = null;
      _dateFilter = AgendaDateFilterType.semua;
      _selectedWitaDate = null;
    });
  }

  Future<void> _pickSingleDate() async {
    final nowWita = AgendaWitaHelper.toWitaDay(_now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedWitaDate ?? nowWita,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (!mounted || picked == null) return;

    setState(() {
      _selectedWitaDate = DateTime(picked.year, picked.month, picked.day);
      _dateFilter = AgendaDateFilterType.pilihTanggal;
    });
  }

  String get _ormawaSummary => _selectedOrmawa ?? 'Semua Ormawa';

  String get _tanggalSummary {
    switch (_dateFilter) {
      case AgendaDateFilterType.semua:
        return 'Semua';
      case AgendaDateFilterType.mingguIni:
        return 'Minggu Ini';
      case AgendaDateFilterType.bulanIni:
        return 'Bulan Ini';
      case AgendaDateFilterType.pilihTanggal:
        final date = _selectedWitaDate;
        if (date == null) return 'Pilih Tanggal';
        return '${date.day}/${date.month}/${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AgendaProvider>();
    final now = _now();
    final ormawaOptions = AgendaFilter.availableOrmawaOptions(provider.agendas);

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          _buildHeaderWithSearch(context),
          if (provider.isFromCache) const AgendaOfflineBanner(),
          Expanded(
            child: _buildBody(context, provider, ormawaOptions, now),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderWithSearch(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: topPadding + 132,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: topPadding + 104,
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
            padding: EdgeInsets.fromLTRB(12, topPadding + 10, 16, 28),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Kembali ke Beranda',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Cari dan Filter Agenda',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: Material(
              elevation: 4,
              shadowColor: AppColors.darkBlue.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(28),
              color: AppColors.white,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari judul agenda...',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                  filled: true,
                  fillColor: AppColors.white,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textPrimary,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(
                      color: AppColors.ftkBlue,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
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
    AgendaProvider provider,
    List<String> ormawaOptions,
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

    final results = AgendaFilter.apply(
      agendas: provider.agendas,
      query: _query,
      selectedOrmawa: _selectedOrmawa,
      dateFilter: _dateFilter,
      selectedWitaDate: _selectedWitaDate,
      now: now,
    );

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _CollapsibleFilterCard(
          key: const Key('filter-card-ormawa'),
          icon: Icons.groups_rounded,
          title: 'Ormawa',
          summary: _ormawaSummary,
          isExpanded: _isOrmawaExpanded,
          onToggle: () =>
              setState(() => _isOrmawaExpanded = !_isOrmawaExpanded),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPillChip(
                  label: 'Semua Ormawa',
                  selected: _selectedOrmawa == null,
                  onTap: () => setState(() => _selectedOrmawa = null),
                ),
                ...ormawaOptions.map(
                  (name) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _FilterPillChip(
                      label: name,
                      selected: _selectedOrmawa == name,
                      onTap: () => setState(() => _selectedOrmawa = name),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CollapsibleFilterCard(
          key: const Key('filter-card-tanggal'),
          icon: Icons.calendar_month_rounded,
          title: 'Tanggal',
          summary: _tanggalSummary,
          isExpanded: _isTanggalExpanded,
          onToggle: () =>
              setState(() => _isTanggalExpanded = !_isTanggalExpanded),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterPillChip(
                    label: 'Semua',
                    selected: _dateFilter == AgendaDateFilterType.semua,
                    unselectedIcon: Icons.calendar_today_outlined,
                    onTap: () => setState(() {
                      _dateFilter = AgendaDateFilterType.semua;
                      _selectedWitaDate = null;
                    }),
                  ),
                  _FilterPillChip(
                    label: 'Minggu Ini',
                    selected: _dateFilter == AgendaDateFilterType.mingguIni,
                    unselectedIcon: Icons.calendar_today_outlined,
                    onTap: () => setState(() {
                      _dateFilter = AgendaDateFilterType.mingguIni;
                      _selectedWitaDate = null;
                    }),
                  ),
                  _FilterPillChip(
                    label: 'Bulan Ini',
                    selected: _dateFilter == AgendaDateFilterType.bulanIni,
                    unselectedIcon: Icons.calendar_today_outlined,
                    onTap: () => setState(() {
                      _dateFilter = AgendaDateFilterType.bulanIni;
                      _selectedWitaDate = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _PickDateButton(
                label: _dateFilter == AgendaDateFilterType.pilihTanggal &&
                        _selectedWitaDate != null
                    ? '${_selectedWitaDate!.day}/${_selectedWitaDate!.month}/'
                        '${_selectedWitaDate!.year}'
                    : 'Pilih Tanggal',
                selected: _dateFilter == AgendaDateFilterType.pilihTanggal,
                onTap: _pickSingleDate,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (results.isEmpty)
          _EmptyFilterState(onReset: _resetFilters)
        else ...[
          Text(
            'Ditemukan ${results.length} agenda',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          ...results.map(
            (agenda) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AgendaListCard(
                agenda: agenda,
                isSelesai: false,
                showDate: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DetailAgendaScreen(
                        agendaId: agenda.id,
                        nowProvider: widget.nowProvider,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CollapsibleFilterCard extends StatelessWidget {
  const _CollapsibleFilterCard({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.isExpanded,
    required this.onToggle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String summary;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.ftkBlue),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (!isExpanded) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.ftkBlue,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child,
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.unselectedIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? unselectedIcon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ftkBlue : AppColors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.ftkBlue : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.white,
                ),
                const SizedBox(width: 6),
              ] else if (unselectedIcon != null) ...[
                Icon(
                  unselectedIcon,
                  size: 16,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? AppColors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickDateButton extends StatelessWidget {
  const _PickDateButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ftkBlue : AppColors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? AppColors.ftkBlue : AppColors.darkBlue,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? Icons.check_rounded : Icons.calendar_today_outlined,
                size: 18,
                color: selected ? AppColors.white : AppColors.textPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? AppColors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  const _EmptyFilterState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          SizedBox(
            width: 140,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: const BoxDecoration(
                    color: AppColors.sky,
                    shape: BoxShape.circle,
                  ),
                ),
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 56,
                  color: AppColors.border,
                ),
                const Positioned(
                  right: 22,
                  bottom: 18,
                  child: Icon(
                    Icons.search_rounded,
                    size: 40,
                    color: AppColors.ftkBlue,
                  ),
                ),
                Positioned(
                  left: 24,
                  bottom: 24,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.ftkBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Tidak ada agenda yang sesuai filter.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Coba ubah kata kunci, pilihan ormawa, atau rentang tanggal.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColors.sky,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: onReset,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Reset Filter',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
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
