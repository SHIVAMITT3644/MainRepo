import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/utils/app_snackbar.dart';
import '../../domestic_staff/model/domestic_staff_model.dart';
import '../controller/daily_pass_controller.dart';

class StaffAttendanceHeading extends StatelessWidget {
  const StaffAttendanceHeading({
    required this.controller,
    super.key,
  });

  final DailyPassController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Text(
            'Staff Attendance',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          '${controller.staffMembers.length} members',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class StaffAttendanceCard extends StatelessWidget {
  const StaffAttendanceCard({
    required this.staff,
    required this.controller,
    super.key,
  });

  final DomesticStaffModel staff;
  final DailyPassController controller;

  Future<void> _callStaff(String phoneNumber) async {
    final uri = Uri(
      scheme: 'tel',
      path: phoneNumber.trim(),
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        AppSnackbar.error(
          message: 'Unable to open the phone dialer.',
        );
      }
    } catch (error) {
      AppSnackbar.error(
        message: 'Unable to open the phone dialer.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.selectedStaff.value?.id == staff.id;

      final card = Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
              blurRadius: 11,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.softPink.withValues(alpha: 0.75),
              child: Text(
                staff.name?.isNotEmpty == true
                    ? staff.name![0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontSize: 19,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.name ?? 'Staff member',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    staff.workType ?? 'Domestic staff',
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
            if (staff.mobileNumber?.isNotEmpty == true)
              IconButton(
                tooltip: 'Call ${staff.name ?? 'staff member'}',
                onPressed: () => _callStaff(staff.mobileNumber!),
                icon: const Icon(
                  Icons.call_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
            if (staff.mobileNumber?.isEmpty != false)
              const SizedBox(width: 8),
          ],
        ),
      );

      return GestureDetector(
        onTap: () => controller.selectStaff(staff),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: isSelected
              ? AnimatedGradientBorder(child: card)
              : card,
        ),
      );
    });
  }
}

class AnimatedGradientBorder extends StatefulWidget {
  const AnimatedGradientBorder({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<AnimatedGradientBorder> createState() =>
      _AnimatedGradientBorderState();
}

class _AnimatedGradientBorderState extends State<AnimatedGradientBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController animationController;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: SweepGradient(
              transform: GradientRotation(
                animationController.value * 2 * math.pi,
              ),
              colors: const [
                Color(0xFFED368A),
                Color(0xFFFF9850),
                Color(0xFF8B65D6),
                Color(0xFF45B9C8),
                Color(0xFFED368A),
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
