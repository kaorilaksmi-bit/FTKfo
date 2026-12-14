/// Konfigurasi runtime aplikasi yang dibaca dari `--dart-define`.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  /// Membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari environment compile-time.
  const AppConfig.fromEnvironment()
      : supabaseUrl = const String.fromEnvironment('SUPABASE_URL'),
        supabaseAnonKey = const String.fromEnvironment('SUPABASE_ANON_KEY');

  final String supabaseUrl;
  final String supabaseAnonKey;

  /// Daftar nama variabel environment yang belum terisi atau tidak valid.
  List<String> get missingOrInvalidKeys {
    final issues = <String>[];
    final trimmedUrl = supabaseUrl.trim();
    final uri = Uri.tryParse(trimmedUrl);
    final isValidHttpUrl = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    if (!isValidHttpUrl) {
      issues.add('SUPABASE_URL');
    }
    if (supabaseAnonKey.trim().isEmpty) {
      issues.add('SUPABASE_ANON_KEY');
    }
    return issues;
  }

  /// Bernilai `true` apabila seluruh konfigurasi Supabase siap digunakan.
  bool get isConfigured => missingOrInvalidKeys.isEmpty;

  /// Memvalidasi konfigurasi dan melempar [StateError] jika belum lengkap.
  void ensureValid() {
    final invalid = missingOrInvalidKeys;
    if (invalid.isNotEmpty) {
      throw StateError(
        'Konfigurasi Supabase belum lengkap atau tidak valid: '
        '${invalid.join(', ')}. Jalankan aplikasi dengan --dart-define-from-file=.env.',
      );
    }
  }
}
