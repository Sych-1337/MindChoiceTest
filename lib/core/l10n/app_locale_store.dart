import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists app language locally (before cloud profile exists).
class AppLocaleStore {
  AppLocaleStore({SharedPreferences? prefs}) : _prefs = prefs;

  static const _key = 'mindchoices_app_locale';

  final SharedPreferences? _prefs;

  Future<AppLanguage> read() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return AppLanguage.fromCode(prefs.getString(_key));
  }

  Future<void> write(AppLanguage language) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_key, language.code);
  }
}
