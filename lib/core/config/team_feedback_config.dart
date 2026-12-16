/// Data anggota tim dan konstanta `mailto:` Feedback FTKfo (`US06-AC2`, `AGENTS.md`).
class TeamMemberInfo {
  const TeamMemberInfo({
    required this.nama,
    required this.nim,
  });

  final String nama;
  final String nim;
}

class TeamFeedbackConfig {
  TeamFeedbackConfig._();

  /// Daftar 4 email tim pengembang sesuai `US06-AC2`.
  static const List<String> feedbackEmails = <String>[
    'laksmi.kaori@student.undiksha.ac.id',
    'pradhana@student.undiksha.ac.id',
    'tina.ellina@student.undiksha.ac.id',
    'gabriel.pranata@student.undiksha.ac.id',
  ];

  /// Daftar lengkap 4 anggota tim pengembang sesuai `AGENTS.md` bagian 9.
  static const List<TeamMemberInfo> teamMembers = <TeamMemberInfo>[
    TeamMemberInfo(nama: 'Ni Komang Laksmi Kaori', nim: '2415051033'),
    TeamMemberInfo(
      nama: 'I Gede Pradhana Subawa Deningrat',
      nim: '2415051030',
    ),
    TeamMemberInfo(nama: 'Tina Ellina Wati', nim: '2415051043'),
    TeamMemberInfo(nama: 'Gabriel Pranata Sembiring', nim: '2415051086'),
  ];

  /// Membuat URI `mailto:` ke seluruh email tim pengembang.
  static Uri buildFeedbackMailtoUri({
    String subject = 'Feedback Aplikasi FTKfo',
  }) {
    return Uri(
      scheme: 'mailto',
      path: feedbackEmails.join(','),
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
  }
}
