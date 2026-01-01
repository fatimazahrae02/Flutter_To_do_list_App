import 'package:flutter/material.dart';
import '../services/local_cache_service.dart';

class SettingsController extends ChangeNotifier {
  final LocalCacheService cache;

  SettingsController(this.cache) {
    _themeMode = _readThemeMode(cache.getThemeMode());
  }

  late ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;

  ThemeMode _readThemeMode(String v) {
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _toValue(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await cache.setThemeMode(_toValue(mode));
  }
}
