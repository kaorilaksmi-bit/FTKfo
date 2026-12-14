import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Layanan inisialisasi dan akses klien Supabase dari konfigurasi `--dart-define`.
class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  /// Menunjukkan apakah [Supabase.initialize] sudah berhasil dijalankan.
  static bool get isInitialized => _initialized;

  /// Memvalidasi [config] lalu menginisialisasi koneksi Supabase.
  static Future<void> initialize({
    AppConfig config = const AppConfig.fromEnvironment(),
    Future<void> Function(String url, String anonKey)? initializer,
  }) async {
    config.ensureValid();
    if (_initialized) return;

    final initFn = initializer ??
        (String url, String anonKey) => Supabase.initialize(
              url: url,
              publishableKey: anonKey,
            );
    await initFn(config.supabaseUrl.trim(), config.supabaseAnonKey.trim());
    _initialized = true;
  }

  /// Mengakses instance [SupabaseClient] setelah inisialisasi berhasil.
  static SupabaseClient get client {
    if (!_initialized) {
      throw StateError('SupabaseService belum diinisialisasi.');
    }
    return Supabase.instance.client;
  }

  /// Reset status internal untuk keperluan unit test.
  static void resetForTest() {
    _initialized = false;
  }
}
