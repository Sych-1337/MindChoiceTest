import 'package:shared_preferences/shared_preferences.dart';

class PersonalizationConsentStore {
  PersonalizationConsentStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const consentKey = 'mindchoices_personalization_consent_at';

  final SharedPreferences? _prefs;

  Future<bool> hasConsent() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.containsKey(consentKey);
  }

  Future<DateTime?> consentGrantedAt() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(consentKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> grantConsent() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(consentKey, DateTime.now().toIso8601String());
  }

  Future<void> revokeConsent() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(consentKey);
  }
}
