import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_bottom_navigation.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/widgets/app_section_title.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final savedCount = ref.watch(savedHeroinesProvider).length;
    final preferredName = ref.watch(userPreferredNameProvider);
    final activeHeroine = ref.watch(activeHeroineProvider);
    final hasHeroine = activeHeroine != null;
    final displayName = preferredName ?? (hasHeroine ? activeHeroine.heroineName : null);

    return AppScaffold(
      body: AppTabScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            const Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
            const SizedBox(height: AppSpacing.lg),
            AppSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.rose,
                    child: Text(
                      (displayName?.isNotEmpty == true ? displayName![0] : 'M').toUpperCase(),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName ?? s.profileAnonymous,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          s.profileSubtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (savedCount > 0) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppSectionTitle(title: s.profileYourProgress),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(child: _StatCard(label: s.profileSavedHeroines, value: '$savedCount')),
                ],
              ),
            ],
            if (hasHeroine) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppSectionTitle(title: s.profileYourFocus),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FocusChip(label: s.lifeAreaTitle(activeHeroine.lifeArea), icon: Icons.work_outline),
                  _FocusChip(label: s.desiredStrengthLabel(activeHeroine.desiredStrength), icon: Icons.favorite_border),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            AppSectionTitle(title: s.profileRecentActivity),
            const SizedBox(height: AppSpacing.md),
            AppSurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                hasHeroine ? s.profileHeroineReady : s.profileNoActivity,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (hasHeroine) ...[
              const SizedBox(height: AppSpacing.xxl),
              AppSectionTitle(title: s.profileAchievements),
              const SizedBox(height: AppSpacing.md),
              AppSurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_outlined, color: AppColors.lavenderDark),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(s.profileFirstHeroine, style: Theme.of(context).textTheme.titleMedium),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppSurfaceCard(
              onTap: () => context.push('/settings'),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
              child: Row(
                children: [
                  const Icon(Icons.settings_outlined, color: AppColors.magenta),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(s.profileAppSettings, style: Theme.of(context).textTheme.titleMedium)),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FocusChip extends StatelessWidget {
  const _FocusChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.navy),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
