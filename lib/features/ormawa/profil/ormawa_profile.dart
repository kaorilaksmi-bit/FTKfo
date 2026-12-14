/// Model profil ormawa FTK.
class OrmawaProfile {
  const OrmawaProfile({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.kontak,
    this.logoUrl,
  });

  final String id;
  final String nama;
  final String deskripsi;
  final String kontak;
  final String? logoUrl;

  factory OrmawaProfile.fromMap(Map<String, dynamic> map) {
    final rawKontak = map['kontak'];
    String kontakValue = '';
    if (rawKontak is Map<String, dynamic>) {
      kontakValue = (rawKontak['kontak'] as String?) ?? '';
    } else if (rawKontak is Map) {
      kontakValue = (rawKontak['kontak']?.toString()) ?? '';
    }

    return OrmawaProfile(
      id: map['id'] as String,
      nama: map['nama'] as String,
      deskripsi: (map['deskripsi'] as String?) ?? '',
      kontak: kontakValue,
      logoUrl: map['logo_url'] as String?,
    );
  }

  OrmawaProfile copyWith({
    String? deskripsi,
    String? kontak,
    String? logoUrl,
  }) {
    return OrmawaProfile(
      id: id,
      nama: nama,
      deskripsi: deskripsi ?? this.deskripsi,
      kontak: kontak ?? this.kontak,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }
}
