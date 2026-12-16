/// Ringkasan profil ormawa untuk tampilan daftar ormawa di Beranda.
class OrmawaSummary {
  const OrmawaSummary({
    required this.id,
    required this.nama,
    this.logoUrl,
    this.updatedAt,
  });

  /// Urutan baku 5 ormawa FTK Undiksha.
  static const List<String> defaultOrder = <String>[
    'BEM FTK',
    'HMJ TI',
    'HMJ TEK-IN',
    'Study Club',
    'POKJA',
  ];

  final String id;
  final String nama;
  final String? logoUrl;
  final DateTime? updatedAt;

  /// Membuat [OrmawaSummary] dari baris tabel `ormawa` Supabase.
  factory OrmawaSummary.fromMap(Map<String, dynamic> map) {
    final rawUpdatedAt = map['updated_at'] as String?;
    return OrmawaSummary(
      id: (map['id'] as String?) ?? '',
      nama: (map['nama'] as String?) ?? '',
      logoUrl: map['logo_url'] as String?,
      updatedAt: rawUpdatedAt != null
          ? DateTime.tryParse(rawUpdatedAt)?.toUtc()
          : null,
    );
  }

  /// Daftar bawaan 5 ormawa tanpa logo untuk fallback offline/gagal muat.
  static List<OrmawaSummary> defaultList() {
    return defaultOrder
        .map((nama) => OrmawaSummary(id: '', nama: nama))
        .toList();
  }

  /// Mengurutkan [items] sesuai [defaultOrder], melengkapi 5 ormawa baku, lalu menaruh nama tak dikenal setelahnya.
  static List<OrmawaSummary> normalizeAndSort(List<OrmawaSummary> items) {
    final byLowerName = <String, OrmawaSummary>{};
    final unknowns = <OrmawaSummary>[];

    final knownLower = defaultOrder.map((e) => e.toLowerCase()).toSet();
    for (final item in items) {
      final trimmed = item.nama.trim();
      if (trimmed.isEmpty) continue;
      final lower = trimmed.toLowerCase();
      if (knownLower.contains(lower)) {
        byLowerName[lower] = item;
      } else {
        unknowns.add(item);
      }
    }

    final result = <OrmawaSummary>[];
    for (final name in defaultOrder) {
      result.add(
        byLowerName[name.toLowerCase()] ?? OrmawaSummary(id: '', nama: name),
      );
    }
    result.addAll(unknowns);
    return result;
  }
}
