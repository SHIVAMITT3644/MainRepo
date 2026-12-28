import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../controller/guard_daily_pass_controller.dart';
import '../../model/guard_attendance_model.dart';

class GuardCheckedInCard extends StatelessWidget {
  final GuardAttendanceModel attendance;
  final GuardDailyPassController controller;

  const GuardCheckedInCard({
    super.key,
    required this.attendance,
    required this.controller,
  });

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '--:--';

    final time = TimeOfDay.fromDateTime(dateTime.toLocal());
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final flat = attendance.flat;
    final staff = attendance.staff;
    final isCheckedOut = attendance.markedOut == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff?.name ?? 'Unknown Staff',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      flat?.displayName ?? 'Flat unavailable',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isCheckedOut
                      ? AppColors.softPeach
                      : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isCheckedOut ? 'Checked Out' : 'Inside',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isCheckedOut
                        ? AppColors.secondary
                        : const Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(
                Icons.login_rounded,
                color: AppColors.primary,
                size: 17,
              ),
              const SizedBox(width: 6),
              Text(
                'In: ${_formatTime(attendance.entryTime)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              if (isCheckedOut) ...[
                const Icon(
                  Icons.logout_rounded,
                  color: AppColors.secondary,
                  size: 17,
                ),
                const SizedBox(width: 6),
                Text(
                  'Out: ${_formatTime(attendance.exitTime)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (!isCheckedOut) ...[
            const SizedBox(height: 14),
            Obx(() {
              final isLoading = controller.isCheckingOut(attendance.id);

              return SizedBox(
                width: double.infinity,
                height: 43,
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () => controller.checkOut(attendance),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Text(
                          'Check Out Attendance',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
