import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';

abstract final class AppBottomBarTheme {
  static BottomBarLayout layout(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return BottomBarLayout(
      width: width - 40,
      offset: 12,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      respectSafeArea: true,
    );
  }

  static const motion = BottomBarMotion.cupertino(
    preset: BottomBarCupertinoMotion.snappy,
    duration: Duration(milliseconds: 420),
    slideStart: Offset(0, 2.5),
  );

  static const scrollBehavior = BottomBarScrollBehavior(
    hideOnScroll: true,
    deltaThreshold: 10,
  );

  static BottomBarThemeData themeData() {
    return BottomBarThemeData(
      barDecoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      iconDecoration: const BoxDecoration(
        color: AppColors.magenta,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x33C70B5B),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      iconWidth: 42,
      iconHeight: 42,
    );
  }

  static BottomBarThemeData themeExtension() => themeData();
}
