import 'dart:ui';

import 'package:anartiststore/shared_prefs_translate_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPrefsTranslatePreferences.getLocaleForHost', () {
    final SharedPrefsTranslatePreferences preferences =
        SharedPrefsTranslatePreferences();

    test('should return Ukrainian locale for "uk.anartist.turskyi.com"', () {
      final Locale? locale = preferences.getLocaleForHost(
        'uk.anartist.turskyi.com',
      );
      expect(locale, const Locale('uk', 'UA'));
    });

    test('should return Polish locale for "pl.anartist.turskyi.com"', () {
      final Locale? locale = preferences.getLocaleForHost(
        'pl.anartist.turskyi.com',
      );
      expect(locale, const Locale('pl', 'PL'));
    });

    test('should return English locale for "en.anartist.turskyi.com"', () {
      final Locale? locale = preferences.getLocaleForHost(
        'en.anartist.turskyi.com',
      );
      expect(locale, const Locale('en', 'GB'));
    });

    test('should return Ukrainian locale for "uk.localhost"', () {
      final Locale? locale = preferences.getLocaleForHost('uk.localhost');
      expect(locale, const Locale('uk', 'UA'));
    });

    test('should return Polish locale for "pl.localhost"', () {
      final Locale? locale = preferences.getLocaleForHost('pl.localhost');
      expect(locale, const Locale('pl', 'PL'));
    });

    test('should return null for domain without subdomains', () {
      final Locale? locale = preferences.getLocaleForHost(
        'anartist.turskyi.com',
      );
      expect(locale, null);
    });

    test('should return null for www domain', () {
      final Locale? locale = preferences.getLocaleForHost(
        'www.anartist.turskyi.com',
      );
      expect(locale, null);
    });

    test('should return null for localhost without subdomain', () {
      final Locale? locale = preferences.getLocaleForHost('localhost');
      expect(locale, null);
    });
  });

  group('SharedPrefsTranslatePreferences preferences persistence', () {
    test(
      'should return saved locale preference when present in prefs',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'selected_locale': 'pl_PL',
        });
        final SharedPrefsTranslatePreferences preferences =
            SharedPrefsTranslatePreferences();

        final Locale? locale = await preferences.getPreferredLocale();
        expect(locale, const Locale('pl', 'PL'));
      },
    );

    test('should save preferred locale to shared preferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPrefsTranslatePreferences preferences =
          SharedPrefsTranslatePreferences();

      await preferences.savePreferredLocale(const Locale('uk', 'UA'));

      final Locale? locale = await preferences.getPreferredLocale();
      expect(locale, const Locale('uk', 'UA'));
    });
  });
}
