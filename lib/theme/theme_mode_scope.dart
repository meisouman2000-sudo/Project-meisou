import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kThemeModeKey = 'theme_mode';

/// アプリ全体でテーマモードを共有・保存するための InheritedWidget
class ThemeModeScope extends InheritedWidget {
  const ThemeModeScope({
    super.key,
    required this.themeMode,
    required this.setThemeMode,
    required super.child,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) setThemeMode;

  static ThemeModeScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeModeScope>();
  }

  @override
  bool updateShouldNotify(ThemeModeScope oldWidget) {
    return oldWidget.themeMode != themeMode;
  }
}

/// 保存されたテーマモードを読み込み
Future<ThemeMode> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final value = prefs.getString(_kThemeModeKey);
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.dark;
  }
}

/// テーマモードを保存
Future<void> saveThemeMode(ThemeMode mode) async {
  final prefs = await SharedPreferences.getInstance();
  final value = mode == ThemeMode.light ? 'light' : 'dark';
  await prefs.setString(_kThemeModeKey, value);
}
