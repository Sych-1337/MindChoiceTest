import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/chapter_area_card.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';

class CurrentChapterScreen extends ConsumerWidget {
  const CurrentChapterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final input = ref.watch(heroineCreationProvider).input;
    final notifier = ref.read(heroineCreationProvider.notifier);

    return OnboardingScaffold(
      body: OnboardingLayout(
        scrollable: false,
        header: OnboardingStepHeader(
          step: 2,
          totalSteps: 5,
          stepLabel: s.stepOf(2, 5),
          title: s.chapterTitle,
          subtitle: s.chapterSubtitle,
          centered: true,
        ),
        body: GridView.count(
          crossAxisCount: 2,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.74,
          children: LifeArea.values.map((area) {
            return ChapterAreaCard(
              title: s.lifeAreaTitle(area),
              description: s.lifeAreaDescription(area),
              assetPath: AssetPaths.chapterIllustration(area.value),
              isSelected: input.lifeArea == area,
              onTap: () {
                final states = CurrentState.forLifeArea(area);
                notifier.applyChapterSelection(area, states.first);
              },
            );
          }).toList(),
        ),
        footer: AppPrimaryButton(
          label: s.commonContinue,
          onPressed: input.isChapterValid ? () => context.push('/onboarding/shape') : null,
        ),
      ),
    );
  }
}
