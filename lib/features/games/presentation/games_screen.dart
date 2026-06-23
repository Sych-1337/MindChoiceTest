import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_chip.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_bottom_navigation.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_section_title.dart';
import 'package:mind_choices_app/core/widgets/app_story_card.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  String _filter = 'all';

  static const _filterKeys = ['all', 'confidence', 'career', 'money', 'growth'];

  String _filterLabel(String key) {
    final s = ref.read(appStringsProvider);
    return switch (key) {
      'all' => s.commonAll,
      'confidence' => s.gamesFilterConfidence,
      'career' => s.gamesFilterCareer,
      'money' => s.gamesFilterMoney,
      'growth' => s.gamesFilterGrowth,
      _ => key,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);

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
                  icon: const Icon(Icons.search, color: AppColors.navy),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppSectionTitle(
              title: s.gamesTitle,
              subtitle: s.gamesSubtitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filterKeys.map((key) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: AppChip(
                      label: _filterLabel(key),
                      isSelected: _filter == key,
                      onTap: () => setState(() => _filter = key),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppStoryCard(
              isFeatured: true,
              isPlayable: heroine != null,
              title: s.homeStoryCityTitle,
              description: s.gamesCityDescription,
              assetPath: AssetPaths.storyStation,
              tags: [
                AppTagData(label: s.gamesFilterCareer, icon: Icons.work_outline, variant: AppTagVariant.rose),
                if (heroine != null)
                  AppTagData(
                    label: s.archetypeTitle(heroine.archetype),
                    icon: Icons.explore_outlined,
                    variant: AppTagVariant.lavender,
                  ),
              ],
              onPlay: heroine != null ? () => context.push('/story/city-of-new-directions') : null,
            ),
            const SizedBox(height: AppSpacing.section),
            AppSectionTitle(title: s.gamesAllGames, actionLabel: s.commonSeeAll),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 240,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  AppStoryCard(
                    title: s.homeStoryParisTitle,
                    description: s.gamesParisDescription,
                    assetPath: AssetPaths.gameMissionParis,
                    category: s.gamesFilterConfidence,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppStoryCard(
                    title: s.gamesSnowyTitle,
                    description: s.gamesSnowyDescription,
                    assetPath: AssetPaths.gameSnowyStory,
                    category: s.gamesFilterGrowth,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppStoryCard(
                    title: s.gamesMillionTitle,
                    description: s.gamesMillionDescription,
                    assetPath: AssetPaths.gameMillionDollar,
                    category: s.gamesFilterMoney,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppStoryCard(
                    title: s.gamesTryAgain,
                    description: s.commonComingSoonEllipsis,
                    assetPath: AssetPaths.gameTryAgain,
                    category: s.gamesFilterGrowth,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            AppSectionTitle(title: s.gamesRecommended, actionLabel: s.commonViewAll),
            const SizedBox(height: AppSpacing.md),
            _RecommendTile(
              label: s.homeDailyReflection,
              title: s.gamesCalmBreak,
              subtitle: s.gamesCalmBreakSubtitle,
              icon: Icons.local_cafe_outlined,
              onTap: () => context.push('/placeholder/reflection'),
            ),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}

class _RecommendTile extends StatelessWidget {
  const _RecommendTile({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String label;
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
          Icon(icon, color: AppColors.magenta, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta)),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
