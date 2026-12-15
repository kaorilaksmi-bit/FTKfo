import '../../agenda/data/agenda.dart';

/// Item agenda milik ormawa pada Dashboard Ormawa beserta jumlah tertarik dan statusnya.
class OrmawaAgendaItem {
  const OrmawaAgendaItem({
    required this.agenda,
    this.tertarikCount = 0,
    this.isDraft = false,
  });

  final Agenda agenda;
  final int tertarikCount;
  final bool isDraft;
}
