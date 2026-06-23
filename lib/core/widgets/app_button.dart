import 'package:flutter/material.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';

enum AppButtonVariant { primary, secondary, ghost }

/// Legacy wrapper — prefer [AppPrimaryButton], [AppSecondaryButton], [AppOutlinedButton].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case AppButtonVariant.primary:
        return AppPrimaryButton(
          label: label,
          onPressed: onPressed,
          isLoading: isLoading,
          trailingIcon: icon,
          expand: expand,
        );
      case AppButtonVariant.secondary:
        return AppOutlinedButton(label: label, onPressed: onPressed, expand: expand);
      case AppButtonVariant.ghost:
        return AppSecondaryButton(label: label, onPressed: onPressed, expand: expand);
    }
  }
}
