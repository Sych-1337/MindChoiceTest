import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';

class ChapterAreaCard extends StatelessWidget {
  const ChapterAreaCard({
    super.key,
    required this.title,
    required this.description,
    required this.assetPath,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final String assetPath;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      isSelected: isSelected,
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final imageHeight = constraints.maxHeight * 0.56;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: SizedBox(
                      height: imageHeight,
                      width: double.infinity,
                      child: ColoredBox(
                        color: AppColors.surfaceSoft,
                        child: Image.asset(
                          assetPath,
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          errorBuilder: (context, error, stackTrace) =>
                              _IllustrationFallback(title: title),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isSelected ? AppColors.magenta : AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                  ),
                ],
              ),
              if (isSelected)
                const Positioned(
                  top: -4,
                  right: -4,
                  child: _ChapterSelectedBadge(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ChapterSelectedBadge extends StatelessWidget {
  const _ChapterSelectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: AppColors.magenta,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.magenta.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, size: 15, color: AppColors.surface),
    );
  }
}

class _IllustrationFallback extends StatelessWidget {
  const _IllustrationFallback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blush, AppColors.lavender, AppColors.rose],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.auto_awesome_outlined,
          size: 36,
          color: AppColors.navySoft.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
