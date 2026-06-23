import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';

class PrivacyNoticeCard extends StatelessWidget {
  const PrivacyNoticeCard({
    super.key,
    required this.strings,
    required this.consentGranted,
    required this.onConsentChanged,
  });

  final AppStrings strings;
  final bool consentGranted;
  final ValueChanged<bool> onConsentChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.blush.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.magenta.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.magenta, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.aboutPrivacyTitle,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(strings.aboutPrivacyBody, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.push('/settings/privacy-data'),
            child: Text(strings.aboutPrivacyLearnMore),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: consentGranted,
            activeColor: AppColors.magenta,
            onChanged: (value) => onConsentChanged(value ?? false),
            title: Text(strings.aboutPrivacyConsent, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
