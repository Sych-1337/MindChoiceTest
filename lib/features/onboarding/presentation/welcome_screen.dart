import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/config/asset_paths.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_artwork.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_fade_in.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/mind_choices_logo.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/onboarding/presentation/recovery_code_sheet.dart';
import 'package:mind_choices_app/features/onboarding/presentation/widgets/onboarding_step_header.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _entrance = Duration(milliseconds: 100);
  static const _stagger = Duration(milliseconds: 90);

  Duration _delay(int step) => _entrance + _stagger * step;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Scaffold(
      body: AppPageBackground(
        animateBackground: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final metrics = _WelcomeMetrics(
                  height: constraints.maxHeight,
                  textScale: textScale,
                );

                final titleStyle = GoogleFonts.playfairDisplay(
                  fontSize: metrics.titleSize,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                  height: 1.12,
                );

                final subtitleStyle = GoogleFonts.manrope(
                  fontSize: metrics.subtitleSize,
                  fontWeight: FontWeight.w400,
                  color: AppColors.navySoft,
                  height: 1.35,
                );

                final bodyStyle = GoogleFonts.manrope(
                  fontSize: metrics.bodySize,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                  height: 1.4,
                );

                final footerStyle = GoogleFonts.manrope(
                  fontSize: metrics.footerSize,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                );

                return Column(
                  children: [
                    SizedBox(height: metrics.topGap),
                    AppFadeIn(
                      delay: _delay(0),
                      child: MindChoicesLogo(height: metrics.logoHeight),
                    ),
                    SizedBox(height: metrics.sectionGap),
                    AppFadeIn(
                      delay: _delay(1),
                      child: Text(
                        s.welcomeTitle,
                        style: titleStyle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: metrics.textGap),
                    AppFadeIn(
                      delay: _delay(2),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          s.welcomeSubtitle,
                          style: subtitleStyle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(height: metrics.sectionGap),
                    Expanded(
                      child: AppFadeIn(
                        delay: _delay(3),
                        duration: const Duration(milliseconds: 900),
                        slideOffset: 16,
                        child: LayoutBuilder(
                          builder: (context, imageConstraints) {
                            final side = min(
                              imageConstraints.maxWidth,
                              imageConstraints.maxHeight,
                            );

                            return Center(
                              child: SizedBox(
                                width: side,
                                height: side,
                                child: AppArtwork(
                                  assetPath: AssetPaths.heroineWelcome,
                                  aspectRatio: 1,
                                  borderRadius: metrics.imageRadius,
                                  elevated: true,
                                  fallbackIcon: Icons.face_3_outlined,
                                  fallbackLabel: s.welcomeHeroineAwaits,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: metrics.sectionGap),
                    AppFadeIn(
                      delay: _delay(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          s.welcomeBody,
                          style: bodyStyle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    SizedBox(height: metrics.footerGap),
                    AppFadeIn(
                      delay: _delay(5),
                      child: AppPrimaryButton(
                        label: s.welcomeCreateHeroine,
                        onPressed: () {
                          ref.read(heroineCreationProvider.notifier).resetAll();
                          context.push('/onboarding/language');
                        },
                      ),
                    ),
                    SizedBox(height: metrics.buttonGap),
                    AppFadeIn(
                      delay: _delay(6),
                      child: AppSecondaryButton(
                        label: s.welcomeAlreadyHaveOne,
                        onPressed: () => _onAlreadyHaveOne(context),
                      ),
                    ),
                    SizedBox(height: metrics.footerGap),
                    AppFadeIn(
                      delay: _delay(7),
                      child: const WelcomeProgressDots(activeIndex: 0, count: 5),
                    ),
                    SizedBox(height: metrics.textGap),
                    AppFadeIn(
                      delay: _delay(8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule,
                            size: metrics.footerSize + 2,
                            color: AppColors.magenta.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 6),
                          Text(s.welcomeTakesOneMinute, style: footerStyle),
                        ],
                      ),
                    ),
                    SizedBox(height: metrics.bottomGap),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _onAlreadyHaveOne(BuildContext context) {
    final heroine = ref.read(activeHeroineProvider);
    if (heroine != null) {
      context.go('/home');
      return;
    }

    showRecoveryCodeSheet(context, ref);
  }
}

class _WelcomeMetrics {
  _WelcomeMetrics({required double height, required double textScale}) {
    final compact = height < 740 || textScale > 1.1;
    final tight = height < 680 || textScale > 1.2;

    topGap = tight ? 4 : (compact ? 8 : 12);
    bottomGap = tight ? 4 : (compact ? 8 : 12);
    sectionGap = tight ? 8 : (compact ? 12 : 16);
    textGap = tight ? 6 : 8;
    footerGap = tight ? 10 : (compact ? 12 : 16);
    buttonGap = tight ? 6 : 8;

    logoHeight = (height * (tight ? 0.075 : compact ? 0.085 : 0.095)).clamp(44.0, 80.0);
    titleSize = tight ? 26 : (compact ? 28 : 32);
    subtitleSize = tight ? 14 : (compact ? 15 : 16);
    bodySize = tight ? 13 : (compact ? 14 : 15);
    footerSize = tight ? 12 : 13;
    imageRadius = tight ? 24.0 : (compact ? 28.0 : 32.0);
  }

  late final double topGap;
  late final double bottomGap;
  late final double sectionGap;
  late final double textGap;
  late final double footerGap;
  late final double buttonGap;
  late final double logoHeight;
  late final double titleSize;
  late final double subtitleSize;
  late final double bodySize;
  late final double footerSize;
  late final double imageRadius;
}
