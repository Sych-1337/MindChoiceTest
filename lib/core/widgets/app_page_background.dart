import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/widgets/app_fade_in.dart';

/// Global watercolor background used across the app.
class AppPageBackground extends StatelessWidget {
  const AppPageBackground({
    super.key,
    required this.child,
    this.backgroundAsset = AssetPaths.appBackground,
    this.animateBackground = false,
  });

  final Widget child;
  final String backgroundAsset;
  final bool animateBackground;

  @override
  Widget build(BuildContext context) {
    Widget backgroundLayer = DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundGradientTop, AppColors.background],
          stops: [0.0, 0.35],
        ),
      ),
      child: Image.asset(
        backgroundAsset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        alignment: Alignment.topCenter,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      ),
    );

    if (animateBackground) {
      backgroundLayer = AppFadeIn(
        delay: Duration.zero,
        duration: const Duration(milliseconds: 650),
        slideOffset: 0,
        child: backgroundLayer,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        backgroundLayer,
        child,
      ],
    );
  }
}

/// Circular back button used on onboarding and settings.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.magenta),
        ),
      ),
    );
  }
}

/// Standard elevated card shell.
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.isSelected = false,
    this.onTap,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: backgroundColor ?? (isSelected ? AppColors.blush : AppColors.surface),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(
        color: isSelected ? AppColors.magenta : AppColors.border,
        width: isSelected ? 2 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.cardShadow.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    );

    final content = Padding(padding: padding, child: child);

    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: content);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: DecoratedBox(decoration: decoration, child: content),
      ),
    );
  }
}
