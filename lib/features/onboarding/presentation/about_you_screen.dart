import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_chip.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';
import 'package:mind_choices_app/features/privacy/presentation/privacy_providers.dart';
import 'package:mind_choices_app/features/privacy/presentation/widgets/privacy_notice_card.dart';

class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  late final TextEditingController _nameController;
  bool _consentGranted = false;

  @override
  void initState() {
    super.initState();
    final input = ref.read(heroineCreationProvider).input;
    _nameController = TextEditingController(text: input.preferredName ?? '');
    _loadConsent();
  }

  Future<void> _loadConsent() async {
    final granted = await ref.read(personalizationConsentStoreProvider).hasConsent();
    if (!mounted) return;
    setState(() => _consentGranted = granted);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final creation = ref.watch(heroineCreationProvider);
    final input = creation.input;
    final notifier = ref.read(heroineCreationProvider.notifier);

    return OnboardingScaffold(
      body: OnboardingLayout(
        header: OnboardingStepHeader(
          step: 4,
          totalSteps: 5,
          stepLabel: s.stepOf(4, 5),
          title: s.aboutTitle,
          subtitle: s.aboutSubtitle,
          centered: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: s.aboutPreferredName,
                hintText: s.aboutPreferredNameHint,
              ),
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                notifier.updateInput(
                  input.copyWith(
                    preferredName: value.trim().isEmpty ? null : value.trim(),
                  ),
                );
                ref.read(userPreferredNameProvider.notifier).state =
                    value.trim().isEmpty ? null : value.trim();
              },
            ),
            const SizedBox(height: AppSpacing.section),
            Text(s.aboutAgeRange, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.aboutAgeRangeHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppChipWrap(
              options: AgeRange.values.map((e) => s.ageRangeLabel(e)).toList(),
              selected: input.ageRange != null ? s.ageRangeLabel(input.ageRange!) : null,
              onSelected: (label) {
                final range = AgeRange.values.firstWhere((e) => s.ageRangeLabel(e) == label);
                notifier.updateInput(input.copyWith(ageRange: range));
              },
            ),
            const SizedBox(height: AppSpacing.section),
            Text(s.aboutNarrativeVoice, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.aboutNarrativeVoiceHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppChipWrap(
              options: NarrativeVoice.values.map((e) => s.narrativeVoiceLabel(e)).toList(),
              selected:
                  input.narrativeVoice != null ? s.narrativeVoiceLabel(input.narrativeVoice!) : null,
              onSelected: (label) {
                final voice =
                    NarrativeVoice.values.firstWhere((e) => s.narrativeVoiceLabel(e) == label);
                notifier.updateInput(input.copyWith(narrativeVoice: voice));
              },
            ),
            const SizedBox(height: AppSpacing.section),
            PrivacyNoticeCard(
              strings: s,
              consentGranted: _consentGranted,
              onConsentChanged: (value) => setState(() => _consentGranted = value),
            ),
          ],
        ),
        footer: AppPrimaryButton(
          label: s.aboutGenerateHeroine,
          onPressed: input.isAboutYouValid && _consentGranted
              ? () async {
                  final lang = ref.read(appLanguageProvider);
                  notifier.updateInput(input.copyWith(appLanguage: lang));
                  notifier.resetGeneration();
                  await ref.read(personalizationConsentStoreProvider).grantConsent();
                  if (!context.mounted) return;
                  context.push('/onboarding/generating');
                }
              : input.isAboutYouValid
                  ? () {
                      AppDialog.showWarning(
                        context,
                        title: s.commonNotice,
                        message: s.aboutPrivacyConsentRequired,
                        confirmLabel: s.commonOk,
                      );
                    }
                  : null,
        ),
      ),
    );
  }
}
