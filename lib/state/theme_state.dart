import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';

class ThemeState extends ChangeNotifier {
  ThemeState(this._storage);

  final SettingsStorage _storage;
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    final dark = await _storage.getDarkMode();
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
  }

  void setDark(bool value) {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _mode) return;

    _mode = newMode;
    notifyListeners();
    _storage.setDarkMode(value);
  }
}
