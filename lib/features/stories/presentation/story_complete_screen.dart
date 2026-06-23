import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/heroine_portrait_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_progress_bar.dart';
import 'package:mind_choices_app/core/widgets/app_quote_card.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';

class StoryCompleteScreen extends ConsumerWidget {
  const StoryCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);
    final play = ref.watch(storyPlayProvider);
    final name = heroine?.heroineName ?? 'Mira';
    final reflection = play.savedReflection ?? s.storyReflectionFallback;

    return AppScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.blush,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, size: 14, color: AppColors.magenta),
                  const SizedBox(width: 6),
                  Text(
                    s.storyChapterComplete,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.magenta,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              s.storyFirstHonestStep(name),
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (heroine != null)
              HeroinePortraitArtwork(heroine: heroine, height: 200, borderRadius: 24)
            else
              AppArtwork(assetPath: AssetPaths.heroineMiraCity, height: 200, borderRadius: 24),
            const SizedBox(height: AppSpacing.xxl),
            AppSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  if (heroine != null)
                    HeroinePortraitArtwork(
                      heroine: heroine,
                      height: 56,
                      width: 56,
                      borderRadius: 28,
                    )
                  else
                    AppArtwork(
                      assetPath: AssetPaths.heroineMiraCity,
                      height: 56,
                      width: 56,
                      borderRadius: 28,
                    ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: Theme.of(context).textTheme.titleLarge),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(s.storyTheStation),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppCircularProgress(value: play.progress > 0 ? play.progress : 0.25),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppQuoteCard(
              quote: s.homeCoachingTipFallback,
              label: s.storyInsight,
              backgroundColor: AppColors.greenSoft,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(s.storyStrengthsUnlocked, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppTag(
                  data: AppTagData(
                    label: s.storyStrengthClarity,
                    icon: Icons.explore_outlined,
                    variant: AppTagVariant.blue,
                  ),
                ),
                AppTag(data: AppTagData(label: s.storyStrengthCourage, icon: Icons.shield_outlined)),
                AppTag(
                  data: AppTagData(
                    label: s.storyStrengthCuriosity,
                    icon: Icons.auto_awesome,
                    variant: AppTagVariant.lavender,
                  ),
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
                      const Icon(Icons.menu_book_outlined, color: AppColors.magenta),
                      const SizedBox(width: 8),
                      Text(s.storySavedReflection, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '"$reflection"',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppPrimaryButton(
              label: s.storyContinueChapter2,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => context.push('/placeholder/chapter-2'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(label: s.storyReturnToGames, onPressed: () => context.go('/games')),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}
