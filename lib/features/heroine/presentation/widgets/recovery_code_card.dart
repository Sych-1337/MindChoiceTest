import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/features/heroine/presentation/recovery_code_provider.dart';

class RecoveryCodeCard extends ConsumerWidget {
  const RecoveryCodeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final codeAsync = ref.watch(recoveryCodeProvider);

    return codeAsync.when(
      loading: () => const AppSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      ),
      error: (error, stackTrace) => const SizedBox.shrink(),
      data: (code) {
        if (code == null || code.isEmpty) return const SizedBox.shrink();

        return AppSurfaceCard(
          backgroundColor: AppColors.lavender.withValues(alpha: 0.35),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                    child: const Icon(Icons.vpn_key_outlined, color: AppColors.magenta, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.recoveryCodeTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.magenta)),
                        Text(
                          s.recoveryCodeHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  code,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        letterSpacing: 6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppOutlinedButton(
                label: s.recoveryCopyCode,
                icon: Icons.copy_rounded,
                expand: true,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (!context.mounted) return;
                  await AppDialog.showSuccess(
                    context,
                    title: s.commonSuccess,
                    message: s.recoveryCodeCopied,
                    confirmLabel: s.commonOk,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
