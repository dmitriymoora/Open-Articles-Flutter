import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_state.dart';

class SettingsStore {
  SettingsStore(this._preferences);

  static const _darkKey = 'settings.dark';
  static const _languageKey = 'settings.language';
  final SharedPreferencesWithCache _preferences;

  SettingsState read() => SettingsState(
    themeMode: _preferences.getBool(_darkKey) == true
        ? ThemeMode.dark
        : ThemeMode.light,
    locale: Locale(_preferences.getString(_languageKey) == 'en' ? 'en' : 'ru'),
  );

  Future<void> saveTheme(bool dark) => _preferences.setBool(_darkKey, dark);

  Future<void> saveLanguage(String language) =>
      _preferences.setString(_languageKey, language);
}
