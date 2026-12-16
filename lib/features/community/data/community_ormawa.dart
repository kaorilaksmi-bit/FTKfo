import 'dart:convert';

import '../../agenda/data/ormawa_summary.dart';

/// Item kontak ormawa yang siap ditampilkan di layar Detail Ormawa.
class OrmawaContactItem {
  const OrmawaContactItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

/// Model profil lengkap ormawa untuk layar `Community` dan `Detail Ormawa`.
class CommunityOrmawa {
  const CommunityOrmawa({
    required this.id,
    required this.nama,
    required this.deskripsi,
    this.logoUrl,
    this.kontak = const <String, dynamic>{},
    this.updatedAt,
  });

  final String id;
  final String nama;
  final String deskripsi;
  final String? logoUrl;
  final Map<String, dynamic> kontak;
  final DateTime? updatedAt;

  /// Membuat [CommunityOrmawa] dari baris tabel `ormawa` Supabase (tanpa `owner_id`).
  factory CommunityOrmawa.fromMap(Map<String, dynamic> map) {
    final rawUpdatedAt = map['updated_at'] as String?;
    return CommunityOrmawa(
      id: (map['id'] as String?) ?? '',
      nama: (map['nama'] as String?) ?? '',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      logoUrl: map['logo_url'] as String?,
      kontak: _parseKontak(map['kontak']),
      updatedAt:
          rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt)?.toUtc() : null,
    );
  }

  /// Membuat [CommunityOrmawa] dari baris tabel SQLite `cached_ormawa`.
  factory CommunityOrmawa.fromCacheMap(Map<String, dynamic> map) {
    final rawUpdatedAt = map['updated_at'] as String?;
    return CommunityOrmawa(
      id: (map['id'] as String?) ?? '',
      nama: (map['nama'] as String?) ?? '',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      logoUrl: map['logo_url'] as String?,
      kontak: _parseKontak(map['kontak_json']),
      updatedAt:
          rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt)?.toUtc() : null,
    );
  }

  /// Mengubah model ini menjadi map untuk disimpan di SQLite `cached_ormawa`.
  Map<String, dynamic> toCacheMap() {
    return <String, dynamic>{
      'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'logo_url': logoUrl,
      'kontak_json': jsonEncode(kontak),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }

  /// Mengembalikan daftar kontak terstruktur dari `kontak` (`{"kontak": "..."}`, `wa`, `ig`, `email`).
  List<OrmawaContactItem> get contactItems {
    if (kontak.isEmpty) return const <OrmawaContactItem>[];

    final items = <OrmawaContactItem>[];
    final normalized = <String, dynamic>{};
    for (final entry in kontak.entries) {
      normalized[entry.key.trim().toLowerCase()] = entry.value;
    }

    final freeText = normalized['kontak']?.toString().trim() ?? '';
    if (freeText.isNotEmpty) {
      items.add(OrmawaContactItem(label: 'Kontak', value: freeText));
    }

    const keyedLabels = <String, String>{
      'wa': 'WhatsApp',
      'ig': 'Instagram',
      'email': 'Email',
    };
    for (final entry in keyedLabels.entries) {
      final value = normalized[entry.key]?.toString().trim() ?? '';
      if (value.isNotEmpty) {
        items.add(OrmawaContactItem(label: entry.value, value: value));
      }
    }

    return items;
  }

  /// Mengurutkan daftar [items] sesuai urutan baku 5 ormawa FTK Undiksha.
  static List<CommunityOrmawa> sortByDefaultOrder(List<CommunityOrmawa> items) {
    final orderIndex = <String, int>{};
    for (var i = 0; i < OrmawaSummary.defaultOrder.length; i++) {
      orderIndex[OrmawaSummary.defaultOrder[i].toLowerCase()] = i;
    }

    final sorted = List<CommunityOrmawa>.from(items);
    sorted.sort((a, b) {
      final idxA = orderIndex[a.nama.trim().toLowerCase()];
      final idxB = orderIndex[b.nama.trim().toLowerCase()];
      if (idxA != null && idxB != null) return idxA.compareTo(idxB);
      if (idxA != null) return -1;
      if (idxB != null) return 1;
      return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
    });
    return sorted;
  }

  static Map<String, dynamic> _parseKontak(dynamic raw) {
    if (raw == null) return const <String, dynamic>{};
    if (raw is Map<String, dynamic>) {
      return Map<String, dynamic>.unmodifiable(raw);
    }
    if (raw is Map) {
      return Map<String, dynamic>.unmodifiable(
        raw.map((key, value) => MapEntry(key.toString(), value)),
      );
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return Map<String, dynamic>.unmodifiable(
            decoded.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      } catch (_) {
        return const <String, dynamic>{};
      }
    }
    return const <String, dynamic>{};
  }
}
