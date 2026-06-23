import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/heroine_portrait_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_quote_card.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/core/widgets/formatted_profile_text.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class AppHeroineProfileCard extends StatelessWidget {
  const AppHeroineProfileCard({
    super.key,
    required this.heroine,
    this.showQuote = true,
    this.onEdit,
    this.compact = false,
    this.strings,
  });

  final Heroine heroine;
  final bool showQuote;
  final VoidCallback? onEdit;
  final bool compact;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeroinePortraitArtwork(
                heroine: heroine,
                height: compact ? 72 : 96,
                width: compact ? 72 : 96,
                borderRadius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(heroine.heroineName, style: Theme.of(context).textTheme.headlineMedium),
                        ),
                        if (onEdit != null)
                          IconButton(
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppTag(
                          data: AppTagData(
                            label: strings?.archetypeTitle(heroine.archetype) ?? heroine.archetype.title,
                            icon: Icons.explore_outlined,
                            variant: AppTagVariant.rose,
                          ),
                        ),
                        AppTag(
                          data: AppTagData(
                            label: strings?.storyWorldTitle(heroine.storyWorld) ?? heroine.storyWorld.title,
                            icon: Icons.location_city_outlined,
                            variant: AppTagVariant.blue,
                          ),
                        ),
                        ...heroine.traits.map(
                          (trait) => AppTag(
                            data: AppTagData(
                              label: trait,
                              variant: AppTagVariant.lavender,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 16),
            Text(
              strings?.heroineCardProfile ?? 'Her profile',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.magenta),
            ),
            const SizedBox(height: 6),
            FormattedProfileText(text: heroine.aiProfile),
          ],
          if (showQuote) ...[
            const SizedBox(height: 14),
            AppQuoteCard(
              quote: heroine.openingLine,
              label: strings?.heroineCardFirstLine ?? 'Her first line',
            ),
          ],
        ],
      ),
    );
  }
}
