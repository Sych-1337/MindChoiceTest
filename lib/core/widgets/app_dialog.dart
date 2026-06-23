import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';

enum AppDialogKind { info, success, warning, error }

/// Styled in-app dialogs matching MindChoices visual language.
abstract final class AppDialog {
  static Future<void> showMessage(
    BuildContext context, {
    required String title,
    required String message,
    AppDialogKind kind = AppDialogKind.info,
    required String confirmLabel,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => _AppDialogBody(
        title: title,
        message: message,
        kind: kind,
        confirmLabel: confirmLabel,
      ),
    );
  }

  static Future<void> showSuccess(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) =>
      showMessage(
        context,
        title: title,
        message: message,
        kind: AppDialogKind.success,
        confirmLabel: confirmLabel,
      );

  static Future<void> showError(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) =>
      showMessage(
        context,
        title: title,
        message: message,
        kind: AppDialogKind.error,
        confirmLabel: confirmLabel,
      );

  static Future<void> showWarning(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) =>
      showMessage(
        context,
        title: title,
        message: message,
        kind: AppDialogKind.warning,
        confirmLabel: confirmLabel,
      );

  /// Non-dismissible progress dialog. Call [hideBlockingProgress] when finished.
  static void showBlockingProgress(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => PopScope(
        canPop: false,
        child: _BlockingProgressDialog(title: title, message: message),
      ),
    );
  }

  static void hideBlockingProgress(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  static Future<bool> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    AppDialogKind kind = AppDialogKind.info,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => _AppDialogBody(
        title: title,
        message: message,
        kind: kind,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    return result ?? false;
  }

  static Future<AppLanguage?> showLanguagePicker(
    BuildContext context, {
    required String title,
    required AppLanguage current,
    required String cancelLabel,
  }) {
    return showDialog<AppLanguage>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => _LanguagePickerDialog(
        title: title,
        current: current,
        cancelLabel: cancelLabel,
      ),
    );
  }
}

class _AppDialogBody extends StatelessWidget {
  const _AppDialogBody({
    required this.title,
    required this.message,
    required this.kind,
    required this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final String message;
  final AppDialogKind kind;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconData = switch (kind) {
      AppDialogKind.success => Icons.check_circle_outline_rounded,
      AppDialogKind.error => Icons.error_outline_rounded,
      AppDialogKind.warning => Icons.info_outline_rounded,
      AppDialogKind.info => Icons.auto_awesome_outlined,
    };
    final iconColor = switch (kind) {
      AppDialogKind.success => const Color(0xFF3D8B5F),
      AppDialogKind.error => AppColors.magenta,
      AppDialogKind.warning => const Color(0xFFB8860B),
      AppDialogKind.info => AppColors.magenta,
    };
    final iconBg = switch (kind) {
      AppDialogKind.success => AppColors.greenSoft,
      AppDialogKind.error => AppColors.blush,
      AppDialogKind.warning => const Color(0xFFFFF4E0),
      AppDialogKind.info => AppColors.blush,
    };

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal + 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: iconColor, size: 28),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (cancelLabel != null) ...[
                AppPrimaryButton(
                  label: confirmLabel,
                  onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSecondaryButton(
                  label: cancelLabel!,
                  onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                ),
              ] else
                AppPrimaryButton(
                  label: confirmLabel,
                  onPressed: onConfirm ?? () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlockingProgressDialog extends StatelessWidget {
  const _BlockingProgressDialog({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal + 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.magenta,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePickerDialog extends StatelessWidget {
  const _LanguagePickerDialog({
    required this.title,
    required this.current,
    required this.cancelLabel,
  });

  final String title;
  final AppLanguage current;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal + 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final option in AppLanguage.values) ...[
                _LanguagePickerTile(
                  option: option,
                  isSelected: current == option,
                  onTap: () => Navigator.of(context).pop(option),
                ),
                if (option != AppLanguage.values.last) const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppSecondaryButton(
                label: cancelLabel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePickerTile extends StatelessWidget {
  const _LanguagePickerTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: isSelected ? AppColors.blush : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isSelected ? AppColors.magenta : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColors.magenta.withValues(alpha: 0.12)
                      : AppColors.greenSoft,
                ),
                child: Text(
                  option.shortLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.nativeLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: AppColors.magenta, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
