import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_empty_state.dart';
import 'package:mind_choices_app/core/widgets/app_heroine_profile_card.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_progress_bar.dart';
import 'package:mind_choices_app/core/widgets/app_bottom_navigation.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_section_title.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/coaching/presentation/heroine_edit_chat_actions.dart';
import 'package:mind_choices_app/features/heroine/presentation/widgets/recovery_code_card.dart';
import 'package:mind_choices_app/features/heroine/presentation/widgets/heroine_portrait_generate_card.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

class HeroineScreen extends ConsumerWidget {
  const HeroineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final heroine = ref.watch(activeHeroineProvider);
    final saved = ref.watch(savedHeroinesProvider);
    final storySession = ref.watch(activeStorySessionProvider);
    final storyProgress = storySession.maybeWhen(
      data: (session) => (session?.progressPercent ?? 0) / 100,
      orElse: () => 0.0,
    );

    if (heroine == null) {
      return AppScaffold(
        body: AppEmptyState(
          title: s.heroineTabEmptyTitle,
          message: s.heroineTabEmptySubtitle,
          actionLabel: s.welcomeCreateHeroine,
          onAction: () => context.go('/welcome'),
        ),
      );
    }

    return AppScaffold(
      body: AppTabScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.sm),
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            AppSectionTitle(
              title: s.heroineTabTitle,
              subtitle: s.heroineTabSubtitle,
              centered: true,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppHeroineProfileCard(
              heroine: heroine,
              strings: s,
              onEdit: () => startHeroineEditChat(context, ref, heroine),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppSurfaceCard(
              onTap: () => startHeroineEditChat(context, ref, heroine),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  const Icon(Icons.auto_fix_high_rounded, color: AppColors.magenta),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.heroineTabCustomizeHeroine, style: Theme.of(context).textTheme.titleMedium),
                        Text(s.heroineTabCustomizeHeroineSubtitle, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            HeroinePortraitGenerateCard(heroine: heroine, strings: s),
            if (heroine.canGeneratePortrait) const SizedBox(height: AppSpacing.lg),
            const RecoveryCodeCard(),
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
                        child: const Icon(Icons.menu_book_outlined, color: AppColors.magenta, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.heroineTabCurrentChapter, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta)),
                            Text(heroine.chapterTitle, style: Theme.of(context).textTheme.titleMedium),
                            Text(s.heroineTabChapterProgress, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      SizedBox(width: 120, child: AppProgressBar(value: storyProgress)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppProgressBar(value: storyProgress, showPercent: true),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: s.heroineTabContinueStory,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push('/story/city-of-new-directions'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppOutlinedButton(
                          label: s.heroineTabEditChoices,
                          icon: Icons.edit_outlined,
                          onPressed: () => context.push('/onboarding/about'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppOutlinedButton(
                          label: s.heroineTabViewProgress,
                          icon: Icons.bar_chart_rounded,
                          onPressed: () => context.push('/story/city-of-new-directions'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppSurfaceCard(
              onTap: () {
                ref.read(heroineCreationProvider.notifier).resetAll();
                context.push('/onboarding/about');
              },
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, color: AppColors.magenta),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.heroineTabCreateNew, style: Theme.of(context).textTheme.titleMedium),
                        Text(s.heroineTabCreateNewSubtitle, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            if (saved.length > 1) ...[
              const SizedBox(height: AppSpacing.section),
              AppSectionTitle(
                title: s.heroineTabSavedHeroines,
                actionLabel: s.commonSeeAll,
                onAction: () {},
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: saved.length,
                  separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
                  itemBuilder: (context, index) => _SavedCard(heroine: saved[index]),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.section),
            AppSectionTitle(title: s.heroineTabStoryStrengths, subtitle: s.heroineTabStoryStrengthsSubtitle),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppTag(data: AppTagData(label: s.desiredStrengthLabel(heroine.desiredStrength), icon: Icons.shield_outlined)),
                AppTag(data: AppTagData(label: s.heroineTabCuriosity, icon: Icons.auto_awesome, variant: AppTagVariant.lavender)),
              ],
            ),
            const SizedBox(height: AppSpacing.section),
          ],
        ),
      ),
    );
  }
}

class _SavedCard extends ConsumerWidget {
  const _SavedCard({required this.heroine});

  final Heroine heroine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final isActive = ref.watch(activeHeroineProvider)?.id == heroine.id;

    return SizedBox(
      width: 200,
      child: AppSurfaceCard(
        onTap: () => ref.read(activeHeroineProvider.notifier).state = heroine,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heroine.heroineName, style: Theme.of(context).textTheme.titleMedium),
            AppTag(data: AppTagData(label: s.archetypeTitle(heroine.archetype))),
            if (isActive)
              Text(s.commonActive, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta)),
          ],
        ),
      ),
    );
  }
}
