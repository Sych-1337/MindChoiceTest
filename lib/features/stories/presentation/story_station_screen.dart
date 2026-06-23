import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_choice_card.dart';
import 'package:mind_choices_app/core/widgets/app_progress_bar.dart';
import 'package:mind_choices_app/core/widgets/app_quote_card.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/domain/story_session_models.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

class StoryStationScreen extends ConsumerWidget {
  const StoryStationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);
    final name = heroine?.heroineName ?? 'Mira';
    final play = ref.watch(storyPlayProvider);
    final progress = play.progress > 0 ? play.progress : 0.1;

    Future<void> choose(String choiceId) async {
      if (heroine == null) return;
      var sessionId = play.sessionId;
      StorySession session;
      if (sessionId == null) {
        session = await ref.read(storyRepositoryProvider).getOrCreateSession(heroineId: heroine.id);
        sessionId = session.id;
        ref.read(storyPlayProvider.notifier).attachSession(sessionId);
      } else {
        session = await ref.read(storyRepositoryProvider).getLatestSession(heroine.id) ??
            await ref.read(storyRepositoryProvider).getOrCreateSession(heroineId: heroine.id);
      }

      final updated = await ref.read(storyRepositoryProvider).saveChoice(
            session: session,
            sceneId: StoryScenes.station,
            choiceId: choiceId,
            progressPercent: 15,
            nextSceneId: StoryScenes.cafe,
          );
      ref.read(storyPlayProvider.notifier).hydrateFromSession(updated);
      ref.invalidate(activeStorySessionProvider);
      if (context.mounted) context.push('/story/reflection/cafe');
    }

    return AppScaffold(
      showBackButton: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Icon(Icons.menu_book_outlined, color: AppColors.magenta, size: 18),
                const SizedBox(width: 6),
                Text(
                  s.storyChapterOf(1),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta),
                ),
                const Spacer(),
                SizedBox(width: 120, child: AppProgressBar(value: progress)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(s.storyTheStation, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.lg),
            AppArtwork(assetPath: AssetPaths.storyStation, height: 200, borderRadius: 24),
            const SizedBox(height: AppSpacing.lg),
            AppNarrativeCard(text: s.storyStationNarrative(name), highlight: s.storyStationNote),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 16, color: AppColors.magenta),
                const SizedBox(width: 6),
                Text(s.storyWhatDoesFirst(name), style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppChoiceCard(
              label: s.storyChoiceNewPaths,
              icon: Icons.signpost_outlined,
              onTap: () => choose('new_paths'),
            ),
            AppChoiceCard(
              label: s.storyChoiceCafe,
              icon: Icons.local_cafe_outlined,
              onTap: () => choose('cafe'),
            ),
            AppChoiceCard(
              label: s.storyChoicePlan,
              icon: Icons.edit_note_outlined,
              onTap: () => choose('plan'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Text(
                s.storyChoicesShapeScene,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.magenta,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}
