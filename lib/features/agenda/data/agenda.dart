/// Model data agenda kegiatan ormawa FTK.
class Agenda {
  const Agenda({
    required this.id,
    required this.ormawaId,
    required this.judul,
    required this.deskripsi,
    required this.mulai,
    required this.selesai,
    required this.lokasi,
    required this.updatedAt,
    this.ormawaNama,
    this.lat,
    this.lng,
    this.posterUrl,
    this.posterLocalPath,
  });

  /// Offset tetap zona waktu WITA (`Asia/Makassar`, UTC+8).
  static const Duration witaOffset = Duration(hours: 8);

  final String id;
  final String ormawaId;
  final String? ormawaNama;
  final String judul;
  final String deskripsi;
  final DateTime mulai;
  final DateTime selesai;
  final String lokasi;
  final double? lat;
  final double? lng;
  final String? posterUrl;
  final String? posterLocalPath;
  final DateTime updatedAt;

  /// Waktu mulai dalam representasi jam dinding WITA (UTC+8).
  DateTime get mulaiWita => mulai.toUtc().add(witaOffset);

  /// Waktu selesai dalam representasi jam dinding WITA (UTC+8).
  DateTime get selesaiWita => selesai.toUtc().add(witaOffset);

  /// Mengembalikan `true` jika waktu selesai WITA sudah lewat terhadap [now].
  bool isSelesaiAt(DateTime now) => now.toUtc().isAfter(selesai.toUtc());

  /// Mengembalikan `true` jika agenda berstatus `Selesai` lebih dari [maxAge].
  bool isExpiredAt(
    DateTime now, {
    Duration maxAge = const Duration(days: 30),
  }) {
    final nowUtc = now.toUtc();
    final selesaiUtc = selesai.toUtc();
    return nowUtc.isAfter(selesaiUtc) && nowUtc.difference(selesaiUtc) > maxAge;
  }

  /// Membuat [Agenda] dari baris respons Supabase (termasuk relasi opsional `ormawa`).
  factory Agenda.fromMap(Map<String, dynamic> map) {
    String? namaOrmawa = map['ormawa_nama'] as String?;
    final rawOrmawa = map['ormawa'];
    if (namaOrmawa == null && rawOrmawa is Map) {
      namaOrmawa = rawOrmawa['nama'] as String?;
    }

    return Agenda(
      id: map['id'] as String,
      ormawaId: map['ormawa_id'] as String,
      ormawaNama: namaOrmawa,
      judul: map['judul'] as String,
      deskripsi: (map['deskripsi'] as String?) ?? '',
      mulai: DateTime.parse(map['mulai'] as String).toUtc(),
      selesai: DateTime.parse(map['selesai'] as String).toUtc(),
      lokasi: map['lokasi'] as String,
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      posterUrl: map['poster_url'] as String?,
      posterLocalPath: map['poster_local_path'] as String?,
      updatedAt: DateTime.parse(map['updated_at'] as String).toUtc(),
    );
  }

  /// Mengonversi [Agenda] ke map untuk disimpan pada tabel SQLite `cached_agenda`.
  Map<String, dynamic> toCacheMap() {
    return <String, dynamic>{
      'id': id,
      'ormawa_id': ormawaId,
      'ormawa_nama': ormawaNama,
      'judul': judul,
      'deskripsi': deskripsi,
      'mulai': mulai.toUtc().toIso8601String(),
      'selesai': selesai.toUtc().toIso8601String(),
      'lokasi': lokasi,
      'lat': lat,
      'lng': lng,
      'poster_url': posterUrl,
      'poster_local_path': posterLocalPath,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  Agenda copyWith({
    String? ormawaNama,
    String? posterLocalPath,
    bool clearPosterLocalPath = false,
  }) {
    return Agenda(
      id: id,
      ormawaId: ormawaId,
      ormawaNama: ormawaNama ?? this.ormawaNama,
      judul: judul,
      deskripsi: deskripsi,
      mulai: mulai,
      selesai: selesai,
      lokasi: lokasi,
      lat: lat,
      lng: lng,
      posterUrl: posterUrl,
      posterLocalPath: clearPosterLocalPath
          ? null
          : (posterLocalPath ?? this.posterLocalPath),
      updatedAt: updatedAt,
    );
  }
}
