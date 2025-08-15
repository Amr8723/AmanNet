import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final ThemeMode themeMode;
  final Locale? locale;
  final bool onboarded;
  const AppSettings({required this.themeMode, required this.locale, required this.onboarded});

  AppSettings copyWith({ThemeMode? themeMode, Locale? locale, bool? onboarded}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      onboarded: onboarded ?? this.onboarded,
    );
  }
}

final sharedPrefsProvider = Provider<SharedPreferences?>((ref) => null);

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController() : super(const AppSettings(themeMode: ThemeMode.system, locale: null, onboarded: false));

  static const _kTheme = 'theme_mode';
  static const _kLocale = 'locale_code';
  static const _kOnboarded = 'onboarded';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_kTheme);
    final theme = themeIndex != null ? ThemeMode.values[themeIndex] : ThemeMode.system;
    final code = prefs.getString(_kLocale);
    final loc = code != null && code.isNotEmpty ? Locale(code) : null;
    final onboarded = prefs.getBool(_kOnboarded) ?? false;
    state = AppSettings(themeMode: theme, locale: loc, onboarded: onboarded);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTheme, mode.index);
  }

  Future<void> setLocale(Locale? locale) async {
    state = state.copyWith(locale: locale);
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_kLocale);
    } else {
      await prefs.setString(_kLocale, locale.languageCode);
    }
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboarded, true);
  }
}

final settingsProvider = StateNotifierProvider<SettingsController, AppSettings>((ref) {
  final c = SettingsController();
  c.load();
  return c;
});