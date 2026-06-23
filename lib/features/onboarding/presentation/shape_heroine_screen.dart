import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_chip.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/shape_heroine_widgets.dart';

class ShapeHeroineScreen extends ConsumerWidget {
  const ShapeHeroineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final input = ref.watch(heroineCreationProvider).input;
    final notifier = ref.read(heroineCreationProvider.notifier);

    return OnboardingScaffold(
      body: OnboardingLayout(
        header: OnboardingStepHeader(
          step: 3,
          totalSteps: 5,
          stepLabel: s.stepOf(3, 5),
          title: s.shapeTitle,
          subtitle: s.shapeSubtitle,
          centered: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShapeSectionLabel(label: s.shapeArchetype),
            const SizedBox(height: AppSpacing.sm),
            for (final archetype in kShapeArchetypes) ...[
              ShapeArchetypeCard(
                archetype: archetype,
                title: s.archetypeTitle(archetype),
                subtitle: s.archetypeShapeSubtitle(archetype),
                isSelected: input.archetype == archetype,
                onTap: () => notifier.selectArchetype(archetype),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            ShapeSectionLabel(label: s.shapeStoryWorld),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < StoryWorld.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ShapeStoryWorldCard(
                      world: StoryWorld.values[i],
                      title: s.storyWorldTitle(StoryWorld.values[i]),
                      isSelected: input.storyWorld == StoryWorld.values[i],
                      onTap: () => notifier.updateInput(
                        input.copyWith(storyWorld: StoryWorld.values[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            ShapeSectionLabel(label: s.shapeDesiredStrength),
            const SizedBox(height: AppSpacing.md),
            AppChipWrap(
              options: kShapeStrengths.map((e) => s.desiredStrengthLabel(e)).toList(),
              selected: input.desiredStrength != null
                  ? s.desiredStrengthLabel(input.desiredStrength!)
                  : null,
              onSelected: (label) {
                final strength = kShapeStrengths.firstWhere(
                  (e) => s.desiredStrengthLabel(e) == label,
                );
                notifier.updateInput(input.copyWith(desiredStrength: strength));
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
        footer: AppPrimaryButton(
          label: s.commonContinue,
          onPressed: input.isShapeValid ? () => context.push('/onboarding/about') : null,
        ),
      ),
    );
  }
}
