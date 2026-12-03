import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'settings_state.dart';
import 'settings_store.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._store) : super(_store.read());

  final SettingsStore _store;

  Future<void> toggleTheme() async {
    final dark = !state.isDark;
    emit(state.copyWith(themeMode: dark ? ThemeMode.dark : ThemeMode.light));
    await _store.saveTheme(dark);
  }

  Future<void> toggleLocale() async {
    final next = state.locale.languageCode == 'ru' ? 'en' : 'ru';
    emit(state.copyWith(locale: Locale(next)));
    await _store.saveLanguage(next);
  }
}
