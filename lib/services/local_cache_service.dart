import 'package:hive_flutter/hive_flutter.dart';

class LocalCacheService {
  static const String _boxName = 'cache';
  late final Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  T? get<T>(String key) => _box.get(key) as T?;
  Future<void> set<T>(String key, T value) => _box.put(key, value);

  static const _kThemeMode = 'themeMode';

  String getThemeMode() => (get<String>(_kThemeMode) ?? 'system');
  Future<void> setThemeMode(String v) => set<String>(_kThemeMode, v);
}
