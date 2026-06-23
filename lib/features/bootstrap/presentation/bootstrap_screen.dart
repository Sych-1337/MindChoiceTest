import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/core/config/ai_config_provider.dart';
import 'package:mind_choices_app/core/widgets/app_loading.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

class BootstrapScreen extends ConsumerStatefulWidget {
  const BootstrapScreen({super.key});

  @override
  ConsumerState<BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends ConsumerState<BootstrapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      await hydrateAiRuntimeConfig(ref);
      if (!mounted) return;

      final onboardingStore = ref.read(onboardingStoreProvider);
      var onboardingCompleted = await onboardingStore.isCompleted();
      final result = await ref.read(bootstrapServiceProvider).run();
      if (!mounted) return;

      if (!onboardingCompleted && result.hasActiveHeroine) {
        await onboardingStore.markCompleted();
        onboardingCompleted = true;
      }
      if (!mounted) return;

      ref.read(userProfileProvider.notifier).state = result.profile;
      await hydrateAppLanguage(ref, profileLocale: result.profile?.locale);
      if (!mounted) return;
      ref.read(firebaseAuthSessionProvider.notifier).state = result.authSession;
      ref.read(bootstrapCompleteProvider.notifier).state = true;

      if (!onboardingCompleted) {
        ref.read(activeHeroineProvider.notifier).state = null;
        ref.read(savedHeroinesProvider.notifier).state = const [];
        context.go('/welcome');
        return;
      }

      if (result.activeHeroine != null) {
        ref.read(activeHeroineProvider.notifier).state = result.activeHeroine;
      }
      if (result.savedHeroines.isNotEmpty) {
        ref.read(savedHeroinesProvider.notifier).state = result.savedHeroines;
      }

      if (result.activeHeroine != null) {
        final storySession = await ref.read(storyRepositoryProvider).getLatestSession(result.activeHeroine!.id);
        if (storySession != null) {
          ref.read(storyPlayProvider.notifier).hydrateFromSession(storySession);
        }
      }

      if (!mounted) return;
      context.go(result.hasActiveHeroine ? '/home' : '/welcome');
    } catch (error) {
      if (!mounted) return;
      ref.read(bootstrapCompleteProvider.notifier).state = true;
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: SparkleLoading()),
    );
  }
}
