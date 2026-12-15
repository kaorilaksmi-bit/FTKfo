/// Hasil pemilihan koordinat dari layar Pilih Lokasi di Peta (`T12`).
class LocationPickerResult {
  const LocationPickerResult({
    this.lat,
    this.lng,
  });

  final double? lat;
  final double? lng;

  bool get hasLocation => lat != null && lng != null;
}
