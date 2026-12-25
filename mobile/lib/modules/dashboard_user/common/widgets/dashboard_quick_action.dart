
import 'package:flutter/material.dart';

import '../../../../common/colors/app_colors.dart';
import 'app_container_card.dart';

class DashboardQuickAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final VoidCallback? onTap;

  const DashboardQuickAction({
    super.key,
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.iconBackgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AppContainerCard(
          padding: const EdgeInsets.symmetric(
  horizontal: 5,
  vertical: 8,
),
          backgroundColor: backgroundColor,
          borderRadius: 11,
          border: Border.all(color: AppColors.transparent),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: iconBackgroundColor,
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
