import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/features/privacy/domain/personalization_field.dart';

class PrivacyDataScreen extends ConsumerWidget {
  const PrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);

    return AppScaffold(
      showBackButton: true,
      title: s.privacyDataTitle,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        children: [
          Text(s.privacyDataIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxl),
          Text(s.privacyDataInputsTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          ...PersonalizationCatalog.fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _FieldCard(strings: s, field: field),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionCard(
            title: s.privacyDataAiValueTitle,
            body: s.privacyDataAiValueBody,
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          _SectionCard(
            title: s.privacyDataAiOverkillTitle,
            body: s.privacyDataAiOverkillBody,
            icon: Icons.block_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          _SectionCard(
            title: s.privacyDataSensitiveTitle,
            body: s.privacyDataSensitiveBody,
            icon: Icons.shield_outlined,
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({required this.strings, required this.field});

  final AppStrings strings;
  final PersonalizationFieldInfo field;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.personalizationFieldTitle(field.id),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            strings.personalizationFieldWhy(field.id),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Badge(
                label: strings.personalizationSensitivity(field.sensitivity),
                color: field.sensitivity == PersonalizationSensitivity.medium
                    ? AppColors.magenta
                    : AppColors.navySoft,
              ),
              _Badge(
                label: field.sentToExternalAi
                    ? strings.privacyBadgeSentToAi
                    : strings.privacyBadgeDeviceOnly,
                color: field.sentToExternalAi ? AppColors.lavender : AppColors.blush,
              ),
              if (field.localGreetingOnly)
                _Badge(label: strings.privacyBadgeGreetingOnly, color: AppColors.rose),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.magenta),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.navy),
      ),
    );
  }
}
