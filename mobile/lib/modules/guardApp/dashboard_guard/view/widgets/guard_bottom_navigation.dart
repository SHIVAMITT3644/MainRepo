import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

import '../../../../../common/colors/app_colors.dart';

class GuardBottomNavigation extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;

  const GuardBottomNavigation({
    super.key,
    required this.activeIndex,
    required this.onTap,
    required this.onAddTap,
  });

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.confirmation_number_rounded,
    Icons.fact_check_rounded,
    Icons.local_shipping_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBottomNavigationBar(
      icons: _icons,
      activeIndex: activeIndex,
      onTap: onTap,
      gapLocation: GapLocation.center,
      notchSmoothness: NotchSmoothness.softEdge,
      leftCornerRadius: 24,
      rightCornerRadius: 24,
      height: 65,
      backgroundColor: AppColors.softPink,
      activeColor: AppColors.primary,
      inactiveColor: AppColors.textSecondary,
      iconSize: 25,
      splashColor: AppColors.primary.withValues(alpha: 0.12),
    );
  }
}
