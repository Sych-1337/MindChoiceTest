import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/privacy/data/settings_store.dart';
import 'package:mind_choices_app/features/privacy/presentation/privacy_providers.dart';

class AppSettings {
  const AppSettings({
    this.gameReminders = true,
    this.dailyReflection = false,
    this.newReleases = true,
    this.language = 'English',
    this.theme = 'Light',
    this.storyTone = 'Warm & encouraging',
    this.personalizedSuggestions = true,
    this.loaded = false,
  });

  final bool gameReminders;
  final bool dailyReflection;
  final bool newReleases;
  final String language;
  final String theme;
  final String storyTone;
  final bool personalizedSuggestions;
  final bool loaded;

  AppSettings copyWith({
    bool? gameReminders,
    bool? dailyReflection,
    bool? newReleases,
    String? language,
    String? theme,
    String? storyTone,
    bool? personalizedSuggestions,
    bool? loaded,
  }) {
    return AppSettings(
      gameReminders: gameReminders ?? this.gameReminders,
      dailyReflection: dailyReflection ?? this.dailyReflection,
      newReleases: newReleases ?? this.newReleases,
      language: language ?? this.language,
      theme: theme ?? this.theme,
      storyTone: storyTone ?? this.storyTone,
      personalizedSuggestions: personalizedSuggestions ?? this.personalizedSuggestions,
      loaded: loaded ?? this.loaded,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._store) : super(const AppSettings()) {
    _load();
  }

  final SettingsStore _store;

  Future<void> _load() async {
    final personalized = await _store.readPersonalizedAi();
    state = state.copyWith(personalizedSuggestions: personalized, loaded: true);
  }

  void toggleGameReminders(bool value) => state = state.copyWith(gameReminders: value);
  void toggleDailyReflection(bool value) => state = state.copyWith(dailyReflection: value);
  void toggleNewReleases(bool value) => state = state.copyWith(newReleases: value);

  Future<void> togglePersonalizedSuggestions(bool value) async {
    state = state.copyWith(personalizedSuggestions: value);
    await _store.writePersonalizedAi(value);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(settingsStoreProvider));
});
