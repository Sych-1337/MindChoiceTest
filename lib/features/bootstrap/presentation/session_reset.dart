import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/security/secure_storage_provider.dart';
import 'package:mind_choices_app/features/bootstrap/data/session_reset_service.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

final sessionResetServiceProvider = Provider<SessionResetService>((ref) {
  return SessionResetService(
    userRepository: ref.watch(userRepositoryProvider),
    secureStorage: ref.watch(secureStorageServiceProvider),
  );
});

Future<SessionResetResult> resetAppSession(
  WidgetRef ref, {
  bool deleteCloudData = true,
}) async {
  final result = await ref.read(sessionResetServiceProvider).reset(
        deleteCloudData: deleteCloudData,
      );

  ref.read(heroineCreationProvider.notifier).resetAll();
  ref.read(activeHeroineProvider.notifier).state = null;
  ref.read(savedHeroinesProvider.notifier).state = const [];
  ref.read(userProfileProvider.notifier).state = null;
  ref.read(firebaseAuthSessionProvider.notifier).state = null;
  ref.read(bootstrapCompleteProvider.notifier).state = false;
  ref.read(storyPlayProvider.notifier).reset();
  ref.read(appLanguageProvider.notifier).state = AppLanguage.en;
  ref.invalidate(activeStorySessionProvider);

  return result;
}
