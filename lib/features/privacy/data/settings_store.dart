import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const personalizedAiKey = 'mindchoices_settings_personalized_ai';

  final SharedPreferences? _prefs;

  Future<bool> readPersonalizedAi({bool defaultValue = true}) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool(personalizedAiKey) ?? defaultValue;
  }

  Future<void> writePersonalizedAi(bool value) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(personalizedAiKey, value);
  }
}
