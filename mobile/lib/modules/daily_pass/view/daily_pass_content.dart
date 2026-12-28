import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../controller/daily_pass_controller.dart';
import '../widgets/attendance_calendar_widget.dart';
import '../widgets/daily_pass_common_widgets.dart';
import '../widgets/staff_attendance_widget.dart';

class DailyPassContent extends StatelessWidget {
  DailyPassContent({super.key});

  final DailyPassController controller =
      Get.isRegistered<DailyPassController>()
          ? Get.find<DailyPassController>()
          : Get.put(DailyPassController());

  static const Color _calendarBackground = Color(0xFFF8F3F5);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.staffController.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 65),
          child: Center(
            child: ThreeDotLoader(),
          ),
        );
      }

      if (!controller.hasStaff) {
        return const DailyPassEmptyState();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAttendanceCard(),
          const SizedBox(height: 25),
          StaffAttendanceHeading(controller: controller),
          const SizedBox(height: 13),
          ...controller.staffMembers.map(
            (staff) => StaffAttendanceCard(
              staff: staff,
              controller: controller,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildAttendanceCard() {
    return Obx(() {
      final staff = controller.selectedStaff.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            staff?.name != null && staff!.name!.isNotEmpty
                ? "${staff.name}'s Attendance Calendar"
                : 'Staff Attendance Calendar',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 17),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 15, 12, 17),
            decoration: BoxDecoration(
              color: _calendarBackground,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: const Color(0xFFE8DFE5),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: staff == null
                ? const CalendarPlaceholder()
                : controller.isCalendarLoading.value
                    ? const CalendarLoading()
                    : controller.isCalendarLoaded.value
                        ? AttendanceCalendarWidget(
                            controller: controller,
                          )
                        : const Padding(
                            padding: EdgeInsets.symmetric(vertical: 35),
                            child: Text(
                              'Attendance could not be loaded.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
          ),
        ],
      );
    });
  }
}
