import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('valid https URL and anon key is configured', () {
      const config = AppConfig(
        supabaseUrl: 'https://contoh-proyek.supabase.co',
        supabaseAnonKey: 'sb_publishable_contoh_key',
      );

      expect(config.isConfigured, isTrue);
      expect(config.missingOrInvalidKeys, isEmpty);
      expect(() => config.ensureValid(), returnsNormally);
    });

    test('empty or invalid URL reports SUPABASE_URL', () {
      const emptyUrl = AppConfig(
        supabaseUrl: '   ',
        supabaseAnonKey: 'sb_publishable_contoh_key',
      );
      const invalidScheme = AppConfig(
        supabaseUrl: 'ftp://contoh.supabase.co',
        supabaseAnonKey: 'sb_publishable_contoh_key',
      );

      expect(emptyUrl.isConfigured, isFalse);
      expect(emptyUrl.missingOrInvalidKeys, ['SUPABASE_URL']);
      expect(() => emptyUrl.ensureValid(), throwsStateError);

      expect(invalidScheme.isConfigured, isFalse);
      expect(invalidScheme.missingOrInvalidKeys, ['SUPABASE_URL']);
    });

    test('empty anon key reports SUPABASE_ANON_KEY', () {
      const config = AppConfig(
        supabaseUrl: 'https://contoh-proyek.supabase.co',
        supabaseAnonKey: '',
      );

      expect(config.isConfigured, isFalse);
      expect(config.missingOrInvalidKeys, ['SUPABASE_ANON_KEY']);
      expect(() => config.ensureValid(), throwsStateError);
    });

    test('missing both values reports both keys', () {
      const config = AppConfig(
        supabaseUrl: '',
        supabaseAnonKey: '',
      );

      expect(config.isConfigured, isFalse);
      expect(
        config.missingOrInvalidKeys,
        ['SUPABASE_URL', 'SUPABASE_ANON_KEY'],
      );
    });
  });
}
