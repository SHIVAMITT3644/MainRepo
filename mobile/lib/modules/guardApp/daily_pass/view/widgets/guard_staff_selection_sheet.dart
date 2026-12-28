import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../../../domestic_staff/model/domestic_staff_model.dart';
import '../../../../flat/model/flat_model.dart';
import '../../controller/guard_daily_pass_controller.dart';

class GuardStaffSelectionSheet extends StatelessWidget {
  final FlatModel flat;
  final GuardDailyPassController controller;

  const GuardStaffSelectionSheet({
    super.key,
    required this.flat,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final staffList = controller.staffForFlat(flat.id);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Domestic Staff',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              flat.displayName,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ...staffList.map(
              (staff) => _StaffAttendanceTile(
                staff: staff,
                flat: flat,
                controller: controller,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffAttendanceTile extends StatelessWidget {
  final DomesticStaffModel staff;
  final FlatModel flat;
  final GuardDailyPassController controller;

  const _StaffAttendanceTile({
    required this.staff,
    required this.flat,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: AppColors.softPink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name ?? 'Unknown Staff',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  staff.workType ?? 'Domestic Staff',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (staff.mobileNumber != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    staff.mobileNumber!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final isMarked = controller.isAttendanceMarked(staff.id);

            if (isMarked) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: Colors.green,
                      size: 15,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Attendance Marked',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              );
            }

            final isLoading = controller.isStaffLoading(staff.id);

            return ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () => controller.checkIn(flat: flat, staff: staff),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.border,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text(
                      'Check In',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
            );
          }),
        ],
      ),
    );
  }
}
