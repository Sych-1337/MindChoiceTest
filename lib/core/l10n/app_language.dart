/// Supported app languages (EN / UA / RU / ES).
enum AppLanguage {
  en('en', 'EN', 'English'),
  uk('uk', 'UA', 'Українська'),
  ru('ru', 'RU', 'Русский'),
  es('es', 'ES', 'Español');

  const AppLanguage(this.code, this.shortLabel, this.nativeLabel);

  final String code;
  final String shortLabel;
  final String nativeLabel;

  /// Name for AI system prompts.
  String get aiLanguageName => switch (this) {
        AppLanguage.en => 'English',
        AppLanguage.uk => 'Ukrainian',
        AppLanguage.ru => 'Russian',
        AppLanguage.es => 'Spanish',
      };

  static AppLanguage fromCode(String? code) {
    if (code == null || code.isEmpty) return AppLanguage.en;
    final normalized = code.trim().toLowerCase();
    for (final language in AppLanguage.values) {
      if (language.code == normalized) return language;
    }
    if (normalized == 'ua') return AppLanguage.uk;
    return AppLanguage.en;
  }
}
