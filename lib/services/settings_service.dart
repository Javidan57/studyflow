import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  Future<int?> readInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.get(key);
    return value is int ? value : null;
  }

  Future<bool?> readBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.get(key);
    return value is bool ? value : null;
  }

  Future<void> writeInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  Future<void> writeBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
}
