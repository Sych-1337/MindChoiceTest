import 'package:shared_preferences/shared_preferences.dart';

/// Persists whether the user finished first-time onboarding (welcome + heroine save).
class OnboardingStore {
  OnboardingStore({SharedPreferences? prefs}) : _prefs = prefs;

  final SharedPreferences? _prefs;

  static const _completedKey = 'mindchoices_onboarding_completed';

  Future<bool> isCompleted() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  Future<void> markCompleted() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
  }

  Future<void> reset() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_completedKey);
  }
}
