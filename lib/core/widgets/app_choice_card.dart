import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';

class AppChoiceCard extends StatelessWidget {
  const AppChoiceCard({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.arrow_forward_ios_rounded,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurfaceCard(
        onTap: onTap,
        backgroundColor: AppColors.surfaceSoft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.rose.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: AppColors.magenta),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.navy)),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class AppSelectionCard extends StatelessWidget {
  const AppSelectionCard({
    super.key,
    required this.title,
    this.description,
    this.assetPath,
    this.isSelected = false,
    required this.onTap,
    this.compact = false,
  });

  final String title;
  final String? description;
  final String? assetPath;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      isSelected: isSelected,
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (assetPath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Image.asset(
                    assetPath!,
                    height: compact ? 64 : 80,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: compact ? 64 : 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        gradient: const LinearGradient(
                          colors: [AppColors.blush, AppColors.lavender],
                        ),
                      ),
                      child: const Icon(Icons.image_outlined, color: AppColors.navySoft),
                    ),
                  ),
                ),
              if (assetPath != null) const SizedBox(height: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isSelected ? AppColors.magenta : AppColors.navy,
                    ),
              ),
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(description!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
          if (isSelected)
            const Positioned(
              top: 0,
              right: 0,
              child: _SelectedBadge(),
            ),
        ],
      ),
    );
  }
}

class _SelectedBadge extends StatelessWidget {
  const _SelectedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(color: AppColors.magenta, shape: BoxShape.circle),
      child: const Icon(Icons.check, size: 14, color: AppColors.surface),
    );
  }
}
