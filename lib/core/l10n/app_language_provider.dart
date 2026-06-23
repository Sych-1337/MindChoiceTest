import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/l10n/app_locale_store.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';

final appLocaleStoreProvider = Provider<AppLocaleStore>((ref) => AppLocaleStore());

final appLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.en);

final appStringsProvider = Provider<AppStrings>((ref) {
  return AppStrings(ref.watch(appLanguageProvider));
});

Future<void> hydrateAppLanguage(WidgetRef ref, {String? profileLocale}) async {
  if (profileLocale != null && profileLocale.isNotEmpty) {
    ref.read(appLanguageProvider.notifier).state = AppLanguage.fromCode(profileLocale);
    await ref.read(appLocaleStoreProvider).write(AppLanguage.fromCode(profileLocale));
    return;
  }

  final cached = await ref.read(appLocaleStoreProvider).read();
  ref.read(appLanguageProvider.notifier).state = cached;
}

Future<void> setAppLanguage(WidgetRef ref, AppLanguage language) async {
  ref.read(appLanguageProvider.notifier).state = language;
  await ref.read(appLocaleStoreProvider).write(language);

  final profile = ref.read(userProfileProvider);
  if (profile != null) {
    final updated = await ref.read(userRepositoryProvider).updatePreferences(locale: language.code);
    ref.read(userProfileProvider.notifier).state = updated;
  }
}
