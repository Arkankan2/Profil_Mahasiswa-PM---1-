import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);

  Future<bool> getDarkMode() async {
    return await _prefs.getBool('dark_mode') ?? false;
  }

  Future<void> setLastEmail(String email) => _prefs.setString('last_email', email);

  Future<String?> getLastEmail() => _prefs.getString('last_email');

  Future<void> clearLastEmail() => _prefs.remove('last_email');
}
