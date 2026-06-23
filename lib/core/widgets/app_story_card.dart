import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';

class AppStoryCard extends StatelessWidget {
  const AppStoryCard({
    super.key,
    required this.title,
    required this.description,
    required this.assetPath,
    this.tags = const [],
    this.isFeatured = false,
    this.isPlayable = false,
    this.onPlay,
    this.category,
    this.strings,
  });

  final String title;
  final String description;
  final String assetPath;
  final List<AppTagData> tags;
  final bool isFeatured;
  final bool isPlayable;
  final VoidCallback? onPlay;
  final String? category;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    if (isFeatured) {
      return _FeaturedStoryCard(
        title: title,
        description: description,
        assetPath: assetPath,
        tags: tags,
        onPlay: isPlayable ? onPlay : null,
        strings: strings,
      );
    }

    return _CatalogStoryCard(
      title: title,
      description: description,
      assetPath: assetPath,
      category: category,
      isPlayable: isPlayable,
      onPlay: onPlay,
      strings: strings,
    );
  }
}

class _FeaturedStoryCard extends StatelessWidget {
  const _FeaturedStoryCard({
    required this.title,
    required this.description,
    required this.assetPath,
    required this.tags,
    this.onPlay,
    this.strings,
  });

  final String title;
  final String description;
  final String assetPath;
  final List<AppTagData> tags;
  final VoidCallback? onPlay;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        color: AppColors.navy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppArtwork(assetPath: assetPath, height: 160, borderRadius: 0),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, size: 14, color: AppColors.rose),
                      const SizedBox(width: 6),
                      Text(
                        strings?.storyCardFeatured ?? 'FEATURED STORY',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.rose,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.surface),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.surface.withValues(alpha: 0.85)),
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: tags.map((t) => AppTag(data: t)).toList()),
                  ],
                  if (onPlay != null) ...[
                    const SizedBox(height: 16),
                    AppPrimaryButton(
                      label: strings?.commonPlayNow ?? 'Play now',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: onPlay,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogStoryCard extends StatelessWidget {
  const _CatalogStoryCard({
    required this.title,
    required this.description,
    required this.assetPath,
    this.category,
    required this.isPlayable,
    this.onPlay,
    this.strings,
  });

  final String title;
  final String description;
  final String assetPath;
  final String? category;
  final bool isPlayable;
  final VoidCallback? onPlay;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppArtwork(assetPath: assetPath, height: 100, borderRadius: AppRadius.lg),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium, maxLines: 2),
                const SizedBox(height: 4),
                Text(description, style: Theme.of(context).textTheme.bodySmall, maxLines: 2),
                const SizedBox(height: 8),
                if (isPlayable)
                  AppPrimaryButton(label: strings?.commonPlay ?? 'Play', expand: false, onPressed: onPlay)
                else
                  Text(
                    strings?.commonComingSoon ?? 'Coming soon',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.lavenderDark,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
