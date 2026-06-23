import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';

class ShapeSectionLabel extends StatelessWidget {
  const ShapeSectionLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.auto_awesome, size: 14, color: AppColors.magenta.withValues(alpha: 0.9)),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class ShapeArchetypeCard extends StatelessWidget {
  const ShapeArchetypeCard({
    super.key,
    required this.archetype,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final Archetype archetype;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      isSelected: isSelected,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox(
              width: 56,
              height: 56,
              child: ColoredBox(
                color: AppColors.surfaceSoft,
                child: Image.asset(
                  AssetPaths.archetypeIllustration(archetype.value),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.face_3_outlined,
                    color: AppColors.navySoft.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isSelected ? AppColors.magenta : AppColors.navy,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ShapeRadioIndicator(selected: isSelected),
        ],
      ),
    );
  }
}

class ShapeStoryWorldCard extends StatelessWidget {
  const ShapeStoryWorldCard({
    super.key,
    required this.world,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final StoryWorld world;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      isSelected: isSelected,
      onTap: onTap,
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(
                world.assetPath,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: AppColors.lavender.withValues(alpha: 0.45),
                  child: Icon(
                    Icons.landscape_outlined,
                    color: AppColors.navySoft.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                  height: 1.2,
                ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          ShapeRadioIndicator(selected: isSelected),
        ],
      ),
    );
  }
}

class ShapeRadioIndicator extends StatelessWidget {
  const ShapeRadioIndicator({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.magenta : AppColors.border,
          width: 1.5,
        ),
        color: selected ? AppColors.magenta : Colors.transparent,
      ),
      child: selected
          ? const Center(
              child: Icon(Icons.circle, size: 8, color: AppColors.surface),
            )
          : null,
    );
  }
}
