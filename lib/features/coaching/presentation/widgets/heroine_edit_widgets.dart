import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/formatted_profile_text.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_edit_patch.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class HeroineEditSnapshotPanel extends StatelessWidget {
  const HeroineEditSnapshotPanel({
    super.key,
    required this.strings,
    required this.heroine,
    required this.pendingPatch,
    required this.expanded,
    required this.onToggle,
  });

  final AppStrings strings;
  final Heroine heroine;
  final HeroineEditPatch? pendingPatch;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final preview = pendingPatch != null && !pendingPatch!.isEmpty
        ? pendingPatch!.apply(heroine)
        : heroine;
    final hasPending = pendingPatch != null && !pendingPatch!.isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
      ),
      child: AppSurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.blush,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_outline, color: AppColors.magenta, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.heroineEditSnapshotTitle,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navy,
                                ),
                          ),
                          Text(
                            hasPending
                                ? strings.heroineEditSnapshotPending(preview.heroineName)
                                : strings.heroineEditSnapshotCurrent(preview.heroineName),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            if (expanded) ...[
              const Divider(height: 1, color: AppColors.border),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AppTag(
                            data: AppTagData(
                              label: strings.archetypeTitle(preview.archetype),
                              variant: AppTagVariant.rose,
                            ),
                          ),
                          AppTag(
                            data: AppTagData(
                              label: strings.storyWorldTitle(preview.storyWorld),
                              variant: AppTagVariant.blue,
                            ),
                          ),
                          ...preview.traits.map(
                            (trait) => AppTag(
                              data: AppTagData(label: trait, variant: AppTagVariant.lavender),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        strings.heroineCardProfile,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.magenta),
                      ),
                      const SizedBox(height: 6),
                      FormattedProfileText(
                        text: preview.aiProfile,
                        emphasizeFirst: false,
                      ),
                      if (hasPending) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          strings.heroineEditSnapshotFields(
                            pendingPatch!.changedFieldLabels().join(', '),
                          ),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.magenta,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HeroineEditSaveAction extends StatelessWidget {
  const HeroineEditSaveAction({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 36, bottom: AppSpacing.md, top: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.magenta),
              )
            : AppOutlinedButton(
                label: label,
                icon: Icons.save_outlined,
                onPressed: onPressed,
              ),
      ),
    );
  }
}
