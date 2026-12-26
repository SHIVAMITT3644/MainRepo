import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../../../../common/services/session_service.dart';

class GuardDrawer extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onPhoneDirectoryTap;
  final VoidCallback onVehicleTap;
  final VoidCallback onProfileTap;
  final VoidCallback onLogoutTap;

  const GuardDrawer({
    super.key,
    required this.onHomeTap,
    required this.onPhoneDirectoryTap,
    required this.onVehicleTap,
    required this.onProfileTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = Get.find<SessionService>().currentUser.value;

    return Drawer(
      width: 300,
      backgroundColor: AppColors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 28, 18, 22),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 29,
                    backgroundColor: AppColors.softPink,
                    child: Icon(
                      Icons.person_rounded,
                      size: 34,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name?.trim().isNotEmpty == true
                              ? user!.name!
                              : 'Guard',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Employee ID: ${user?.employeeId ?? '-'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 14),
            _DrawerItem(
              icon: Icons.home_rounded,
              title: 'Home',
              selected: true,
              onTap: onHomeTap,
            ),
            _DrawerItem(
              icon: Icons.phone_rounded,
              title: 'Phone Directory',
              onTap: onPhoneDirectoryTap,
            ),
            _DrawerItem(
              icon: Icons.directions_car_rounded,
              title: 'Vehicle',
              onTap: onVehicleTap,
            ),
            _DrawerItem(
              icon: Icons.person_outline_rounded,
              title: 'Profile',
              onTap: onProfileTap,
            ),
            const Spacer(),
            const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
              child: _DrawerItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                iconColor: Colors.red.shade600,
                titleColor: Colors.red.shade600,
                onTap: onLogoutTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.primary
        : titleColor ?? AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected ? AppColors.softPink : AppColors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor ?? foreground),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
