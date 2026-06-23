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
import 'package:mind_choices_app/core/widgets/app_empty_state.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_bottom_navigation.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_section_title.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);
    final preferredName = ref.watch(userPreferredNameProvider);

    if (heroine == null) {
      return AppScaffold(
        body: AppEmptyState(
          title: s.homeWelcomeTitle,
          message: s.homeWelcomeSubtitle,
          actionLabel: s.welcomeCreateHeroine,
          onAction: () => context.go('/welcome'),
        ),
      );
    }

    final greetingName = preferredName ?? heroine.heroineName;

    return AppScaffold(
      body: AppTabScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Expanded(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
                IconButton(
                  onPressed: () {},
                  icon: Badge(
                    label: const Text('2'),
                    child: const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(s.homeWelcomeBack(greetingName), style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.sm),
            Text(s.homeContinueStory, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xxl),
            _ContinueJourneyCard(heroine: heroine),
            const SizedBox(height: AppSpacing.section),
            AppSectionTitle(
              title: s.homeExploreGames,
              actionLabel: s.commonSeeAll,
              onAction: () => context.go('/games'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _ExploreGameTile(
                    title: s.homeStoryCityTitle,
                    subtitle: s.homeStoryCityTags,
                    assetPath: AssetPaths.worldCity,
                    onTap: () => context.push('/story/city-of-new-directions'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _ExploreGameTile(
                    title: s.homeStoryParisTitle,
                    subtitle: s.commonComingSoonEllipsis,
                    assetPath: AssetPaths.gameMissionParis,
                    comingSoon: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            AppSectionTitle(title: s.homeForYouToday, actionLabel: s.commonViewAll),
            const SizedBox(height: AppSpacing.md),
            _QuickTile(
              title: s.homeJournal,
              subtitle: s.homeJournalSubtitle,
              icon: Icons.edit_note_outlined,
              onTap: () => context.push('/placeholder/journal'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _QuickTile(
              title: s.homeDailyReflection,
              subtitle: s.homeDailyReflectionSubtitle,
              icon: Icons.wb_sunny_outlined,
              onTap: () => context.push('/placeholder/reflection'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _QuickTile(
              title: s.homeSavedHeroines,
              subtitle: s.homeSavedHeroinesSubtitle,
              icon: Icons.favorite_border,
              onTap: () => context.go('/heroine'),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppSurfaceCard(
              onTap: () => context.push('/coaching'),
              backgroundColor: AppColors.greenSoft,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                    child: const Icon(Icons.auto_awesome, color: AppColors.magenta, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.homeCoachingTip, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.magenta)),
                        Text(
                          heroine.reflectionPrompt?.isNotEmpty == true
                              ? heroine.reflectionPrompt!
                              : s.homeCoachingTipFallback,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.navy),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  AppOutlinedButton(
                    label: s.homeSeeTip,
                    onPressed: () => context.push('/coaching'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}

class _ContinueJourneyCard extends ConsumerWidget {
  const _ContinueJourneyCard({required this.heroine});

  final Heroine heroine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final worldName = s.storyWorldTitle(heroine.storyWorld);

    return AppSurfaceCard(
      backgroundColor: AppColors.blush,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.homeContinueJourney, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            s.homeHeroineExploring(heroine.heroineName, worldName),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeroinePortraitArtwork(
                heroine: heroine,
                height: 100,
                width: 90,
                borderRadius: 16,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppTag(
                      data: AppTagData(
                        label: s.archetypeTitle(heroine.archetype),
                        icon: Icons.explore_outlined,
                      ),
                    ),
                    AppTag(
                      data: AppTagData(
                        label: worldName,
                        icon: Icons.location_city_outlined,
                        variant: AppTagVariant.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: s.commonContinue,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: () => context.push('/story/city-of-new-directions'),
          ),
        ],
      ),
    );
  }
}

class _ExploreGameTile extends StatelessWidget {
  const _ExploreGameTile({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    this.onTap,
    this.comingSoon = false,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final VoidCallback? onTap;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 200,
      child: AppSurfaceCard(
        onTap: comingSoon ? null : onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppArtwork(assetPath: assetPath, height: 88, borderRadius: 12),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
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
          const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
