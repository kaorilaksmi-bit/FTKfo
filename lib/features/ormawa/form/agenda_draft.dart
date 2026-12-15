/// Model 1 draft lokal agenda ormawa yang disimpan di SQLite.
class AgendaDraft {
  const AgendaDraft({
    required this.judul,
    required this.deskripsi,
    required this.tanggalIso,
    required this.jamMulai,
    required this.jamSelesai,
    required this.lokasi,
    required this.updatedAt,
  });

  final String judul;
  final String deskripsi;
  final String tanggalIso;
  final String jamMulai;
  final String jamSelesai;
  final String lokasi;
  final DateTime updatedAt;

  Map<String, Object?> toMap() {
    return {
      'id': 'active_draft',
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal_iso': tanggalIso,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'lokasi': lokasi,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory AgendaDraft.fromMap(Map<String, Object?> map) {
    return AgendaDraft(
      judul: (map['judul'] as String?) ?? '',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      tanggalIso: (map['tanggal_iso'] as String?) ?? '',
      jamMulai: (map['jam_mulai'] as String?) ?? '',
      jamSelesai: (map['jam_selesai'] as String?) ?? '',
      lokasi: (map['lokasi'] as String?) ?? '',
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
    );
  }
}
