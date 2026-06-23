import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/privacy/data/personalization_consent_store.dart';
import 'package:mind_choices_app/features/privacy/data/settings_store.dart';
import 'package:mind_choices_app/features/settings/presentation/settings_provider.dart';

final personalizationConsentStoreProvider = Provider<PersonalizationConsentStore>((ref) {
  return PersonalizationConsentStore();
});

final settingsStoreProvider = Provider<SettingsStore>((ref) {
  return SettingsStore();
});

final personalizationConsentProvider = FutureProvider<bool>((ref) async {
  return ref.watch(personalizationConsentStoreProvider).hasConsent();
});

final aiPersonalizationEnabledProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).personalizedSuggestions;
});
