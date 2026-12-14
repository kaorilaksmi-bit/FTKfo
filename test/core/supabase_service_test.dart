import 'package:flutter_test/flutter_test.dart';
import 'package:ftkfo/core/config/app_config.dart';
import 'package:ftkfo/core/services/supabase_service.dart';

void main() {
  setUp(SupabaseService.resetForTest);

  group('SupabaseService', () {
    test('throws StateError when accessing client before initialization', () {
      expect(SupabaseService.isInitialized, isFalse);
      expect(() => SupabaseService.client, throwsStateError);
    });

    test('does not call initializer when config is invalid', () async {
      var called = false;
      const invalidConfig = AppConfig(supabaseUrl: '', supabaseAnonKey: '');

      await expectLater(
        () => SupabaseService.initialize(
          config: invalidConfig,
          initializer: (_, _) async {
            called = true;
          },
        ),
        throwsStateError,
      );
      expect(called, isFalse);
      expect(SupabaseService.isInitialized, isFalse);
    });

    test('initializes once with trimmed credentials', () async {
      var callCount = 0;
      String? passedUrl;
      String? passedKey;
      const validConfig = AppConfig(
        supabaseUrl: '  https://contoh-proyek.supabase.co  ',
        supabaseAnonKey: '  sb_publishable_contoh_key  ',
      );

      await SupabaseService.initialize(
        config: validConfig,
        initializer: (url, anonKey) async {
          callCount++;
          passedUrl = url;
          passedKey = anonKey;
        },
      );
      await SupabaseService.initialize(
        config: validConfig,
        initializer: (_, _) async {
          callCount++;
        },
      );

      expect(callCount, 1);
      expect(passedUrl, 'https://contoh-proyek.supabase.co');
      expect(passedKey, 'sb_publishable_contoh_key');
      expect(SupabaseService.isInitialized, isTrue);
    });
  });
}
