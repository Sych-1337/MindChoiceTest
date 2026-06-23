import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/core/widgets/app_error_state.dart';
import 'package:mind_choices_app/core/widgets/app_heroine_profile_card.dart';
import 'package:mind_choices_app/core/widgets/app_loading.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';

String localizedAuthMessage(AppStrings s, FirebaseAuthSession session) {
  if (session.canUseFirestore) return '';

  return switch (session.lastErrorCode) {
    'operation-not-allowed' || 'admin-restricted-operation' => s.authAnonymousDisabled,
    'network-request-failed' => s.authNoNetwork,
    'internal-error' => s.authInitializing,
    _ => s.authNotReady,
  };
}

class GeneratingScreen extends ConsumerStatefulWidget {
  const GeneratingScreen({super.key});

  @override
  ConsumerState<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends ConsumerState<GeneratingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startGeneration());
  }

  Future<void> _startGeneration() async {
    final notifier = ref.read(heroineCreationProvider.notifier);
    await notifier.generate();
    if (!mounted) return;

    final status = ref.read(heroineCreationProvider).status;
    if (status == GenerationStatus.success) {
      context.go('/onboarding/meet');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final creation = ref.watch(heroineCreationProvider);

    return OnboardingScaffold(
      showBack: false,
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),
          const Spacer(),
          if (creation.status == GenerationStatus.loading) ...[
            const SparkleLoading(),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              s.generatingMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (creation.status == GenerationStatus.error) ...[
            AppErrorState(
              message: s.heroineErrorMessage(creation.errorMessage),
              onRetry: _startGeneration,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppOutlinedButton(
              label: s.commonGoBack,
              onPressed: () => context.go('/onboarding/about'),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class MeetHeroineScreen extends ConsumerStatefulWidget {
  const MeetHeroineScreen({super.key});

  @override
  ConsumerState<MeetHeroineScreen> createState() => _MeetHeroineScreenState();
}

class _MeetHeroineScreenState extends ConsumerState<MeetHeroineScreen> {
  bool _saving = false;

  Future<void> _saveHeroine() async {
    if (_saving) return;

    final s = ref.read(appStringsProvider);
    final heroine = ref.read(heroineCreationProvider.notifier).buildHeroineFromGenerated();
    if (heroine == null) return;

    setState(() => _saving = true);

    try {
      final input = ref.read(heroineCreationProvider).input;
      final session = await FirebaseAuthService.ensureSignedIn();
      ref.read(firebaseAuthSessionProvider.notifier).state = session;

      if (session.canUseFirestore) {
        final updatedProfile = await ref.read(userRepositoryProvider).updatePreferences(
              preferredName: input.preferredName,
              ageRange: input.ageRange,
              narrativeVoice: input.narrativeVoice,
              locale: input.appLanguage.code,
            );
        ref.read(userProfileProvider.notifier).state = updatedProfile;
        await ref.read(appLocaleStoreProvider).write(input.appLanguage);
        await ref.read(heroineRepositoryProvider).saveActiveHeroine(heroine);
      } else {
        await ref.read(appLocaleStoreProvider).write(input.appLanguage);
        await ref.read(localHeroineStoreProvider).saveActiveHeroine(heroine);
      }

      ref.read(activeHeroineProvider.notifier).state = heroine;
      final saved = ref.read(savedHeroinesProvider);
      ref.read(savedHeroinesProvider.notifier).state = [
        heroine,
        ...saved.where((h) => h.id != heroine.id),
      ];

      await ref.read(onboardingStoreProvider).markCompleted();

      if (!mounted) return;

      if (!session.canUseFirestore) {
        await AppDialog.showWarning(
          context,
          title: s.commonNotice,
          message: localizedAuthMessage(s, session),
          confirmLabel: s.commonOk,
        );
      } else {
        final code = ref.read(userProfileProvider)?.recoveryCode;
        if (code != null && code.isNotEmpty) {
          await AppDialog.showSuccess(
            context,
            title: s.commonSuccess,
            message: s.meetSavedToCloud(code),
            confirmLabel: s.commonOk,
          );
        }
      }

      if (!mounted) return;
      context.go('/home');
    } catch (error, stackTrace) {
      debugPrint('Heroine save failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      try {
        await ref.read(localHeroineStoreProvider).saveActiveHeroine(heroine);
        ref.read(activeHeroineProvider.notifier).state = heroine;
        final saved = ref.read(savedHeroinesProvider);
        ref.read(savedHeroinesProvider.notifier).state = [
          heroine,
          ...saved.where((h) => h.id != heroine.id),
        ];
        await ref.read(onboardingStoreProvider).markCompleted();
        if (!mounted) return;
        await AppDialog.showWarning(
          context,
          title: s.commonNotice,
          message: s.meetSavedLocally,
          confirmLabel: s.commonOk,
        );
        if (!mounted) return;
        context.go('/home');
      } catch (_) {
        await AppDialog.showError(
          context,
          title: s.commonErrorTitle,
          message: s.meetSaveFailed,
          confirmLabel: s.commonOk,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final creation = ref.watch(heroineCreationProvider);
    final profile = ref.watch(userProfileProvider);
    final content = creation.generatedContent;
    final input = creation.input;

    if (content == null) {
      return OnboardingScaffold(
        showBack: false,
        body: Center(
          child: AppPrimaryButton(label: s.commonStartOver, onPressed: () => context.go('/welcome')),
        ),
      );
    }

    final heroinePreview = ref.read(heroineCreationProvider.notifier).buildHeroineFromGenerated();
    final artwork = input.storyWorld?.assetPath ?? AssetPaths.heroineMiraCity;

    return OnboardingScaffold(
      showBack: false,
      footer: _MeetHeroineFooter(
        saving: _saving,
        recoveryCode: profile?.recoveryCode,
        onSave: _saveHeroine,
        onCreateAnother: () {
          ref.read(heroineCreationProvider.notifier).resetAll();
          context.go('/onboarding/language');
        },
      ),
      body: OnboardingLayout(
        header: OnboardingStepHeader(
          step: 5,
          totalSteps: 5,
          stepLabel: s.stepOf(5, 5),
          title: s.meetTitle,
          subtitle: s.meetSubtitle,
          centered: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppArtwork(
              assetPath: artwork,
              height: 200,
              borderRadius: 24,
              fallbackIcon: Icons.face_3_outlined,
              fallbackLabel: content.heroineName,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (heroinePreview != null)
              AppHeroineProfileCard(heroine: heroinePreview, strings: s)
            else ...[
              Text(
                content.heroineName,
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppTag(
                    data: AppTagData(
                      label: input.archetype != null ? s.archetypeTitle(input.archetype!) : '',
                    ),
                  ),
                  AppTag(
                    data: AppTagData(
                      label: input.storyWorld != null ? s.storyWorldTitle(input.storyWorld!) : '',
                      variant: AppTagVariant.blue,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text(
              content.chapterTitle,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (content.reflectionPrompt.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                content.reflectionPrompt,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _MeetHeroineFooter extends ConsumerWidget {
  const _MeetHeroineFooter({
    required this.saving,
    required this.recoveryCode,
    required this.onSave,
    required this.onCreateAnother,
  });

  final bool saving;
  final String? recoveryCode;
  final VoidCallback onSave;
  final VoidCallback onCreateAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPrimaryButton(
          label: saving ? s.commonSaving : s.meetSaveHeroine,
          onPressed: saving ? null : onSave,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(
          label: s.meetCreateAnother,
          onPressed: onCreateAnother,
        ),
        const SizedBox(height: AppSpacing.md),
        _RecoveryCodeHint(code: recoveryCode, strings: s),
      ],
    );
  }
}

class _RecoveryCodeHint extends StatelessWidget {
  const _RecoveryCodeHint({
    required this.code,
    required this.strings,
  });

  final String? code;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final codeStyle = theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      color: AppColors.magenta,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.blush.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.vpn_key_outlined, size: 16, color: AppColors.magenta),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: code == null
                ? Text(
                    strings.meetRecoveryCodePending,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  )
                : Text.rich(
                    TextSpan(
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      children: _recoveryCodeSpans(code!, codeStyle),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _recoveryCodeSpans(String recoveryCode, TextStyle? codeStyle) {
    const placeholder = '{code}';
    final template = strings.meetRecoveryCodeSaved(placeholder);
    final parts = template.split(placeholder);
    if (parts.length != 2) {
      return [TextSpan(text: strings.meetRecoveryCodeSaved(recoveryCode))];
    }

    return [
      TextSpan(text: parts[0]),
      TextSpan(text: recoveryCode, style: codeStyle),
      TextSpan(text: parts[1]),
    ];
  }
}
