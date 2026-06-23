import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';

class AppBottomNavigation extends ConsumerWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final labels = [s.navHome, s.navGames, s.navHeroine, s.navProfile];
    const icons = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
      _NavItem(icon: Icons.sports_esports_outlined, activeIcon: Icons.sports_esports),
      _NavItem(icon: Icons.face_3_outlined, activeIcon: Icons.face_3),
      _NavItem(icon: Icons.person_outline, activeIcon: Icons.person),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: BottomBarItems(
        spacing: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final item = icons[index];
          final selected = index == currentIndex;

          return BottomBarItem(
            icon: Icon(item.icon, size: 24, color: AppColors.textSecondary),
            selectedIcon: Icon(item.activeIcon, size: 24, color: AppColors.magenta),
            label: Text(
              labels[index],
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.magenta : AppColors.textSecondary,
                height: 1.2,
              ),
            ),
            selected: selected,
            color: AppColors.textSecondary,
            selectedColor: AppColors.magenta,
            onTap: () => onTap(index),
          );
        }),
      ),
    );
  }
}

/// Scrollable tab body with bottom padding so content can scroll above the floating bar.
class AppTabScrollView extends StatelessWidget {
  const AppTabScrollView({
    super.key,
    required this.child,
    this.padding,
    this.physics,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  static const _barOffset = 12.0;
  static const _contentGap = 24.0;
  static const _fallbackBarHeight = 76.0;

  static double bottomInset(BuildContext context, double barHeight) {
    final measuredBar = barHeight > 0 ? barHeight : _fallbackBarHeight;
    return measuredBar + _barOffset + _contentGap;
  }

  @override
  Widget build(BuildContext context) {
    final scope = BottomBarScope.maybeOf(context);
    if (scope == null) {
      return SingleChildScrollView(
        physics: physics,
        padding: padding,
        child: child,
      );
    }

    return ValueListenableBuilder<double>(
      valueListenable: scope.barHeight,
      builder: (context, barHeight, child) {
        final base = padding?.resolve(Directionality.of(context)) ?? EdgeInsets.zero;
        final bottom = base.bottom + bottomInset(context, barHeight);

        return SingleChildScrollView(
          physics: physics,
          padding: base.copyWith(bottom: bottom),
          child: child,
        );
      },
      child: child,
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.activeIcon});

  final IconData icon;
  final IconData activeIcon;
}
