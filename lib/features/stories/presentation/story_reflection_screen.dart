import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_play_provider.dart';
import 'package:mind_choices_app/features/stories/presentation/story_session_provider.dart';

class StoryReflectionScreen extends ConsumerStatefulWidget {
  const StoryReflectionScreen({super.key});

  @override
  ConsumerState<StoryReflectionScreen> createState() => _StoryReflectionScreenState();
}

class _StoryReflectionScreenState extends ConsumerState<StoryReflectionScreen> {
  String? _selected;
  final _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final name = ref.watch(activeHeroineProvider)?.heroineName ?? 'Mira';
    final options = [
      s.storyReflectionOpt1,
      s.storyReflectionOpt2,
      s.storyReflectionOpt3,
      s.storyWriteOwn,
    ];
    final showCustom = _selected == s.storyWriteOwn;

    return AppScaffold(
      showBackButton: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            Text(s.storyChapterOf(2), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.magenta)),
            const SizedBox(height: AppSpacing.sm),
            Text(s.storyCafeTitle, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.lg),
            AppArtwork(assetPath: AssetPaths.storyCafe, height: 180, borderRadius: 24),
            const SizedBox(height: AppSpacing.lg),
            Text(
              s.storyCafeNarrative(name),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppSurfaceCard(
              backgroundColor: AppColors.surfaceSoft,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: AppColors.magenta, shape: BoxShape.circle),
                        child: const Icon(Icons.spa_outlined, color: AppColors.surface, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(s.storyReflection, style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      const Icon(Icons.auto_awesome, size: 16, color: AppColors.magenta),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    s.storyWhichSentence(name),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...options.map((option) {
                    final selected = _selected == option;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppSurfaceCard(
                        isSelected: selected,
                        onTap: () => setState(() => _selected = option),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: Row(
                          children: [
                            _RadioDot(selected: selected),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: Text(option, style: Theme.of(context).textTheme.bodyMedium)),
                            if (option == s.storyWriteOwn)
                              const Icon(Icons.edit_outlined, size: 18, color: AppColors.navySoft),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (showCustom) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _customController,
                      decoration: InputDecoration(hintText: s.storyWriteOwnHint),
                      maxLines: 2,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: s.storySaveReflection,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: _selected == null
                        ? null
                        : () async {
                            if (_selected == s.storyWriteOwn && _customController.text.trim().isEmpty) {
                              await AppDialog.showWarning(
                                context,
                                title: s.commonNotice,
                                message: s.storyWriteSentenceRequired,
                                confirmLabel: s.commonOk,
                              );
                              return;
                            }

                            final heroine = ref.read(activeHeroineProvider);
                            if (heroine == null) return;

                            var session = await ref.read(storyRepositoryProvider).getLatestSession(heroine.id);
                            session ??= await ref.read(storyRepositoryProvider).getOrCreateSession(heroineId: heroine.id);

                            final prompt = s.storyWhichSentence(heroine.heroineName);
                            final custom = _selected == s.storyWriteOwn ? _customController.text.trim() : null;
                            final updated = await ref.read(storyRepositoryProvider).saveReflection(
                                  session: session,
                                  prompt: prompt,
                                  selectedAnswer: _selected!,
                                  customAnswer: custom,
                                );

                            ref.read(storyPlayProvider.notifier).hydrateFromSession(updated);
                            ref.invalidate(activeStorySessionProvider);
                            if (!context.mounted) return;
                            context.go('/story/complete');
                          },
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

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? AppColors.magenta : AppColors.border, width: 2),
        color: selected ? AppColors.magenta : Colors.transparent,
      ),
      child: selected ? const Icon(Icons.circle, size: 8, color: AppColors.surface) : null,
    );
  }
}
