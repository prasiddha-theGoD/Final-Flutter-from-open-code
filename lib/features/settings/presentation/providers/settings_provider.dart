import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/settings_datasource.dart';

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final dataSource = ref.read(settingsDataSourceProvider);
  return ThemeModeNotifier(dataSource: dataSource);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SettingsDataSource _dataSource;

  ThemeModeNotifier({required SettingsDataSource dataSource})
      : _dataSource = dataSource,
        super(_getInitialTheme(dataSource));

  static ThemeMode _getInitialTheme(SettingsDataSource dataSource) {
    final saved = dataSource.getThemeMode();
    switch (saved) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    _dataSource.setThemeMode(mode.name);
  }
}
