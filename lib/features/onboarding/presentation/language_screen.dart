import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final selected = ref.watch(appLanguageProvider);
    final creation = ref.watch(heroineCreationProvider);
    final notifier = ref.read(heroineCreationProvider.notifier);

    return OnboardingScaffold(
      body: OnboardingLayout(
        header: OnboardingStepHeader(
          step: 1,
          totalSteps: 5,
          stepLabel: s.stepOf(1, 5),
          title: s.languageTitle,
          subtitle: s.languageSubtitle,
          centered: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final language in AppLanguage.values) ...[
              _LanguageOptionCard(
                language: language,
                isSelected: selected == language,
                onTap: () async {
                  await setAppLanguage(ref, language);
                  notifier.updateInput(creation.input.copyWith(appLanguage: language));
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
        footer: AppPrimaryButton(
          label: s.commonContinue,
          onPressed: () {
            final lang = ref.read(appLanguageProvider);
            notifier.updateInput(creation.input.copyWith(appLanguage: lang));
            context.push('/onboarding/chapter');
          },
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: isSelected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35) : theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? theme.colorScheme.primary : theme.dividerColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? theme.colorScheme.primary.withValues(alpha: 0.12)
                      : theme.colorScheme.surfaceContainerHighest,
                ),
                child: Text(
                  language.shortLabel,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  language.nativeLabel,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
