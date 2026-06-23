import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.body,
    this.footer,
    this.showBack = true,
  });

  final Widget body;
  final Widget? footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                    child: Row(
                      children: [
                        if (showBack) const AppBackButton() else const SizedBox(width: 44),
                        const Expanded(
                          child: Center(child: MindChoicesLogo(size: MindChoicesLogoSize.small)),
                        ),
                        const SizedBox(width: 44),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                      child: body,
                    ),
                  ),
                  if (footer != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.94),
                        border: Border(
                          top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.md,
                          AppSpacing.pageHorizontal,
                          AppSpacing.lg,
                        ),
                        child: footer!,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingStepHeader extends StatelessWidget {
  const OnboardingStepHeader({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.stepLabel,
    required this.title,
    required this.subtitle,
    this.centered = false,
  });

  final int step;
  final int totalSteps;
  final String stepLabel;
  final String title;
  final String subtitle;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              stepLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.magenta,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          subtitle,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 4,
            backgroundColor: AppColors.border,
            color: AppColors.magenta,
          ),
        ),
      ],
    );
  }
}

class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.header,
    required this.body,
    this.footer,
    this.scrollable = true,
  });

  final Widget header;
  final Widget body;
  final Widget? footer;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final content = scrollable ? SingleChildScrollView(child: body) : body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: AppSpacing.md),
        Expanded(child: content),
        if (footer != null) ...[
          const SizedBox(height: AppSpacing.md),
          footer!,
        ],
      ],
    );
  }
}

class WelcomeProgressDots extends StatelessWidget {
  const WelcomeProgressDots({super.key, this.activeIndex = 0, this.count = 4});

  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 10 : 8,
          height: active ? 10 : 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.magenta : const Color(0xFFD4DCE8),
          ),
        );
      }),
    );
  }
}
