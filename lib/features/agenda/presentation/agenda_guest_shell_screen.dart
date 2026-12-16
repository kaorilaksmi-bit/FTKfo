import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../community/presentation/community_screen.dart';
import '../../saved/presentation/agenda_saya_screen.dart';
import '../../saved/presentation/saved_provider.dart';
import 'activity_list_screen.dart';
import 'agenda_provider.dart';
import 'beranda_screen.dart';

/// Shell navigasi 4 tab sementara untuk mode tamu (`Beranda`, `Agenda`, `Komunitas`, `Tersimpan`).
class AgendaGuestShellScreen extends StatefulWidget {
  const AgendaGuestShellScreen({
    super.key,
    this.nowProvider,
  });

  final DateTime Function()? nowProvider;

  @override
  State<AgendaGuestShellScreen> createState() => _AgendaGuestShellScreenState();
}

class _AgendaGuestShellScreenState extends State<AgendaGuestShellScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AgendaProvider>().loadAgendas();
      try {
        context.read<SavedProvider>().loadSavedAndCounts();
      } on ProviderNotFoundException {
        // Opsional pada widget test terisolasi tanpa SavedProvider.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      BerandaScreen(
        onOpenActivityList: () => setState(() => _currentIndex = 1),
        onOpenCommunity: () => setState(() => _currentIndex = 2),
        nowProvider: widget.nowProvider,
      ),
      ActivityListScreen(
        onBackToBeranda: () => setState(() => _currentIndex = 0),
        nowProvider: widget.nowProvider,
      ),
      CommunityScreen(
        nowProvider: widget.nowProvider,
      ),
      // TODO(T14): Ganti placeholder ini dengan layar Agenda Saya. -> Selesai di T14.
      AgendaSayaScreen(
        nowProvider: widget.nowProvider,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Komunitas',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Tersimpan',
          ),
        ],
      ),
    );
  }
}
