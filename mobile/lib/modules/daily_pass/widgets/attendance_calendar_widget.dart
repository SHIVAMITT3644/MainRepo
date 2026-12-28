import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../common/colors/app_colors.dart';
import '../controller/daily_pass_controller.dart';

class AttendanceCalendarWidget extends StatelessWidget {
  const AttendanceCalendarWidget({
    required this.controller,
    super.key,
  });

  final DailyPassController controller;

  static const Color _presentColor = Color(0xFF219B60);
  static const Color _absentColor = Color(0xFFD94747);

  @override
  Widget build(BuildContext context) {
    final joinedAt = controller.registrationDate.value ?? DateTime.now();
    final today = DateTime.now();

    final firstDay = DateTime(
      joinedAt.year,
      joinedAt.month,
      joinedAt.day,
    );

    final lastDay = DateTime(today.year, today.month, today.day);

    var focusedDay = controller.focusedDay.value;

    if (focusedDay.isBefore(firstDay)) {
      focusedDay = firstDay;
    }

    if (focusedDay.isAfter(lastDay)) {
      focusedDay = lastDay;
    }

    final monthStart = DateTime(
      controller.selectedMonth.value.year,
      controller.selectedMonth.value.month,
      1,
    );

    final monthEnd = DateTime(
      monthStart.year,
      monthStart.month + 1,
      0,
    );

    final eligibleStart = firstDay.isAfter(monthStart)
        ? firstDay
        : monthStart;

    final eligibleEnd = lastDay.isBefore(monthEnd)
        ? lastDay
        : monthEnd;

    final eligibleDays = eligibleEnd.isBefore(eligibleStart)
        ? 0
        : eligibleEnd.difference(eligibleStart).inDays + 1;

    final presentCount = controller.attendanceByDay.values
        .where((status) => status == 'present')
        .length;

    final absentCount = math.max(0, eligibleDays - presentCount);

    final firstAvailableMonth = DateTime(firstDay.year, firstDay.month);
    final currentMonth = DateTime(today.year, today.month);

    final canNavigatePrevious = monthStart.isAfter(firstAvailableMonth);
    final canNavigateNext = monthStart.isBefore(currentMonth);

    return Column(
      children: [
        TableCalendar(
          firstDay: firstDay,
          lastDay: lastDay.isBefore(firstDay) ? firstDay : lastDay,
          focusedDay: focusedDay,
          calendarFormat: CalendarFormat.month,
          startingDayOfWeek: StartingDayOfWeek.sunday,
          availableGestures: AvailableGestures.horizontalSwipe,
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
            headerPadding: const EdgeInsets.only(
              top: 2,
              bottom: 2,
            ),
            leftChevronPadding: const EdgeInsets.all(5),
            rightChevronPadding: const EdgeInsets.all(5),
            leftChevronVisible: canNavigatePrevious,
            rightChevronVisible: canNavigateNext,
            leftChevronIcon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.primary,
              size: 21,
            ),
            rightChevronIcon: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primary,
              size: 21,
            ),
            titleTextStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          daysOfWeekHeight: 31,
          daysOfWeekStyle: const DaysOfWeekStyle(
            weekdayStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            weekendStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          rowHeight: 51,
          calendarStyle: const CalendarStyle(
            outsideDaysVisible: false,
            cellMargin: EdgeInsets.all(2),
            cellPadding: EdgeInsets.zero,
          ),
          enabledDayPredicate: (day) {
            final date = DateTime(day.year, day.month, day.day);
            return !date.isBefore(firstDay) && !date.isAfter(lastDay);
          },
          onPageChanged: controller.changeMonth,
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focused) {
              return _buildAttendanceDay(day);
            },
            todayBuilder: (context, day, focused) {
              return _buildAttendanceDay(day, isToday: true);
            },
            disabledBuilder: (context, day, focused) {
              return _buildAttendanceDay(day, isDisabled: true);
            },
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 12,
          runSpacing: 12,
          children: [
            _AttendanceLegend(
              color: _presentColor,
              label: 'Present ($presentCount)',
            ),
            _AttendanceLegend(
              color: _absentColor,
              label: 'Absent ($absentCount)',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAttendanceDay(
    DateTime day, {
    bool isToday = false,
    bool isDisabled = false,
  }) {
    final status = isDisabled
        ? null
        : (controller.attendanceByDay[day.day] ?? 'absent');

    final Color foreground;
    final Color? background;

    if (isToday) {
      foreground = Colors.white;
      background = AppColors.primary;
    } else if (status == 'present') {
      foreground = _presentColor;
      background = null;
    } else if (status == 'absent') {
      foreground = _absentColor;
      background = null;
    } else {
      foreground = const Color(0xFFC9C5C9);
      background = null;
    }

    final Color dotColor = status == 'present'
        ? _presentColor
        : status == 'absent'
            ? _absentColor
            : const Color(0xFFB8B8C0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 37,
          width: 37,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              color: foreground,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Container(
          height: 6,
          width: 6,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _AttendanceLegend extends StatelessWidget {
  const _AttendanceLegend({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 9,
          width: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
