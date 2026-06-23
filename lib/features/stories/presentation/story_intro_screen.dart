import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_progress_bar.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_story_card.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/domain/story_session_models.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

class StoryIntroScreen extends ConsumerStatefulWidget {
  const StoryIntroScreen({super.key});

  @override
  ConsumerState<StoryIntroScreen> createState() => _StoryIntroScreenState();
}

class _StoryIntroScreenState extends ConsumerState<StoryIntroScreen> {
  bool _starting = false;

  Future<void> _startChapter() async {
    final heroine = ref.read(activeHeroineProvider);
    if (heroine == null || _starting) return;

    setState(() => _starting = true);
    try {
      final session = await ref.read(storyRepositoryProvider).getOrCreateSession(heroineId: heroine.id);
      ref.read(storyPlayProvider.notifier).hydrateFromSession(session);
      ref.invalidate(activeStorySessionProvider);

      if (!mounted) return;
      if (session.isCompleted) {
        context.go('/story/complete');
      } else if (session.currentSceneId == StoryScenes.cafe && session.lastChoiceId != null) {
        context.push('/story/reflection/cafe');
      } else {
        context.push('/story/scene/station');
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);
    final play = ref.watch(storyPlayProvider);
    final progress = play.progress;

    return AppScaffold(
      showBackButton: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            Text(s.commonStory, style: Theme.of(context).textTheme.displaySmall),
            Text(
              heroine != null ? s.storyBeginChapter(heroine.heroineName) : s.storyBeginFirstChapter,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppStoryCard(
              strings: s,
              isFeatured: true,
              isPlayable: true,
              title: s.homeStoryCityTitle,
              description: s.storyCityDescription,
              assetPath: AssetPaths.storyStation,
              tags: [
                AppTagData(label: s.gamesFilterCareer, icon: Icons.work_outline),
                if (heroine != null)
                  AppTagData(
                    label: s.archetypeTitle(heroine.archetype),
                    icon: Icons.explore_outlined,
                    variant: AppTagVariant.lavender,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
                        child: const Icon(Icons.menu_book_outlined, color: AppColors.magenta),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.storyChapterOf(1),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta),
                            ),
                            Text(s.storyTheStation, style: Theme.of(context).textTheme.titleLarge),
                          ],
                        ),
                      ),
                      AppArtwork(assetPath: AssetPaths.storyStation, height: 56, width: 56, borderRadius: 12),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppProgressBar(value: progress, showPercent: true),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: _starting ? s.commonLoading : s.storyStartChapter,
                    isLoading: _starting,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: heroine == null || _starting ? null : _startChapter,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppOutlinedButton(label: s.storyStoryMap, icon: Icons.map_outlined, onPressed: () {}),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(s.storyWhatToExpect, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _ExpectRow(icon: Icons.call_split, title: s.storyChoicesCount, subtitle: s.storyChoicesSubtitle),
            _ExpectRow(
              icon: Icons.edit_note_outlined,
              title: s.storyReflectionExercise,
              subtitle: s.storyReflectionExerciseSubtitle,
            ),
            _ExpectRow(
              icon: Icons.cloud_done_outlined,
              title: s.storySavedAutomatically,
              subtitle: s.storySavedAutomaticallySubtitle,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(s.storyUpcomingChapters, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _LockedChapterRow(chapterLabel: s.storyChapterN(2), title: s.storyTheCafe, subtitle: s.commonComingSoon),
            _LockedChapterRow(chapterLabel: s.storyChapterN(3), title: s.storyTheCrossroads, subtitle: s.commonComingSoon),
            _LockedChapterRow(chapterLabel: s.storyChapterN(4), title: s.storyTheHorizon, subtitle: s.commonComingSoon),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}

class _LockedChapterRow extends StatelessWidget {
  const _LockedChapterRow({
    required this.chapterLabel,
    required this.title,
    required this.subtitle,
  });

  final String chapterLabel;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppSurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_outline, color: AppColors.textSecondary, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chapterLabel, style: Theme.of(context).textTheme.bodySmall),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpectRow extends StatelessWidget {
  const _ExpectRow({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.magenta),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
