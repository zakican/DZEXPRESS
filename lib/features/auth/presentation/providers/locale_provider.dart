import 'package:flutter/material.dart' as flutter show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'locale_provider.g.dart';

const _kLocaleKey = 'preferred_locale';

@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  @override
  flutter.Locale build() => const flutter.Locale('ar');

  Future<void> setLocale(flutter.Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
  }

  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocaleKey) ?? 'ar';
    state = flutter.Locale(code);
  }
}

// Alias so main.dart can use localeProvider consistently
final localeProvider = localeNotifierProvider;

/// True when the current locale is Arabic (RTL layout)
final isRtlProvider = Provider<bool>((ref) {
  final locale = ref.watch(localeProvider);
  return locale.languageCode == 'ar';
});
