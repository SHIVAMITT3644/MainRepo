import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/app_colors.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? subtitle;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;
  final bool isPrefixPresent;
  final bool showBackButton;
  final bool showMenuButton;
  final Color? color;

  const AppHeader({
    super.key,
    this.title,
    this.subtitle,
    this.onProfileTap,
    this.onLogoutTap,
    this.isPrefixPresent = true,
    this.showBackButton = false,
    this.showMenuButton = false,
    this.color,
  });

  @override
  Size get preferredSize => const Size.fromHeight(75);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: color ?? AppColors.white,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 75,
      titleSpacing: 16,
      title: Row(
        children: [
          GestureDetector(
            onTap: showBackButton ? () => Get.back() : onProfileTap,
            child: showBackButton
                ? const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textPrimary,
                    size: 23,
                  )
                : showMenuButton
                ? const Icon(
                    Icons.menu_rounded,
                    color: AppColors.textPrimary,
                    size: 29,
                  )
                : const CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.softPink,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: 27,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        if (isPrefixPresent)
                          const TextSpan(
                            text: 'Hii, ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        TextSpan(
                          text: title!.trim().split(' ').first,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
