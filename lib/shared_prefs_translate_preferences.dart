import 'dart:ui';

import 'package:anartiststore/enums/language.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsTranslatePreferences implements ITranslatePreferences {
  static const String _kSelectedLocaleKey = 'selected_locale';

  @override
  Future<Locale?> getPreferredLocale() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? localeCode = prefs.getString(_kSelectedLocaleKey);
    if (localeCode != null) {
      return _parseLocale(localeCode);
    } else {
      if (kIsWeb) {
        return getLocaleForHost(Uri.base.host);
      } else {
        return null;
      }
    }
  }

  @override
  Future<void> savePreferredLocale(Locale locale) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSelectedLocaleKey, locale.toString());
  }

  Locale? getLocaleForHost(String host) {
    if (host.contains('.')) {
      final String prefix = host.split('.').first.toLowerCase();
      if (prefix.length == 2) {
        for (final Language language in Language.values) {
          final String langCode = language.isoLanguageCode
              .split('_')
              .first
              .toLowerCase();
          if (prefix == langCode) {
            return _parseLocale(language.isoLanguageCode);
          } else {
            // Continue checking remaining languages.
          }
        }
        return null;
      } else {
        return null;
      }
    } else {
      return null;
    }
  }

  Locale _parseLocale(String localeCode) {
    final List<String> parts = localeCode.split('_');
    if (parts.length == 1) {
      return Locale(parts[0]);
    } else {
      return Locale(parts[0], parts[1]);
    }
  }
}
