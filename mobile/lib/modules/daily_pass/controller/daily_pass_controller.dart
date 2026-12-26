import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../../domestic_staff/controller/domestic_staff_controller.dart';
import '../../domestic_staff/model/domestic_staff_model.dart';
import '../../flat/controller/flat_controller.dart';
import '../service/staff_attendance_api_service.dart';

class DailyPassController extends GetxController {
  final StaffAttendanceApiService _apiService =
      StaffAttendanceApiService();

  late final DomesticStaffController staffController;
  late final FlatController flatController;

  final Rxn<DomesticStaffModel> selectedStaff =
      Rxn<DomesticStaffModel>();

  final RxBool isCalendarLoading = false.obs;
  final RxBool isCalendarLoaded = false.obs;

  final RxMap<int, String> attendanceByDay = <int, String>{}.obs;

  final Rxn<DateTime> registrationDate = Rxn<DateTime>();

  final Rx<DateTime> focusedDay = DateTime.now().obs;
  final Rx<DateTime> selectedMonth = DateTime.now().obs;

  int _selectionRequest = 0;

  List<DomesticStaffModel> get staffMembers =>
      staffController.staffMembers.toList();

  String? get selectedFlatId => flatController.selectedFlatId;

  bool get hasStaff => staffController.staffMembers.isNotEmpty;

  @override
  void onInit() {
    super.onInit();

    flatController = Get.isRegistered<FlatController>()
        ? Get.find<FlatController>()
        : Get.put(FlatController());

    staffController = Get.isRegistered<DomesticStaffController>()
        ? Get.find<DomesticStaffController>()
        : Get.put(DomesticStaffController());

    loadStaff();
  }

  Future<void> loadStaff() async {
    selectedStaff.value = null;
    attendanceByDay.clear();
    registrationDate.value = null;
    isCalendarLoaded.value = false;

    // Ensure the user's flats are ready before loading domestic staff.
    // FlatController prevents duplicate requests if the dashboard is
    // already loading the same data.
    if (selectedFlatId == null && !flatController.isLoading.value) {
      await flatController.loadMyFlats();
    } else if (selectedFlatId == null && flatController.isLoading.value) {
      await flatController.loadMyFlats();
    }

    final flatId = selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      staffController.staffMembers.clear();
      return;
    }

    await staffController.loadStaff(flatId);
  }

  Future<void> selectStaff(DomesticStaffModel staff) async {
    final staffId = staff.id;
    final flatId = selectedFlatId;

    if (staffId == null || flatId == null || flatId.isEmpty) {
      return;
    }

    final requestId = ++_selectionRequest;

    selectedStaff.value = staff;
    isCalendarLoading.value = true;
    isCalendarLoaded.value = false;
    attendanceByDay.clear();

    final joinedAt = staff.joinedAt ?? DateTime.now();
    final joinedDate = DateTime(
      joinedAt.year,
      joinedAt.month,
      joinedAt.day,
    );

    registrationDate.value = joinedDate;

    final now = DateTime.now();
    final initialMonth = DateTime(
      now.year,
      now.month,
    );

    selectedMonth.value = initialMonth.isBefore(
      DateTime(joinedDate.year, joinedDate.month),
    )
        ? DateTime(joinedDate.year, joinedDate.month)
        : initialMonth;

    focusedDay.value = selectedMonth.value;

    try {
      // Keep the loading animation visible even for fast API responses.
      final minimumLoading = Future.delayed(
        const Duration(milliseconds: 800),
      );

      final result = await _apiService.getStaffCalendar(
        staffId: staffId,
        flatId: flatId,
        month: selectedMonth.value.month,
        year: selectedMonth.value.year,
      );

      await minimumLoading;

      if (requestId != _selectionRequest) return;

      final attendance = result['attendance'];

      if (attendance is List) {
        for (final item in attendance) {
          if (item is! Map) continue;

          final dateValue = DateTime.tryParse(
            item['attendanceDate']?.toString() ?? '',
          );

          if (dateValue == null) continue;

          final day = dateValue.toLocal().day;

          final status = item['status']?.toString().toLowerCase();
          final markedIn = item['markedIn'] == true;

          if (markedIn || status == 'present') {
            attendanceByDay[day] = 'present';
          } else if (status == 'absent') {
            attendanceByDay[day] = 'absent';
          }
        }
      }

      isCalendarLoaded.value = true;
    } catch (error) {
      debugPrint('Daily pass calendar error: $error');

      if (requestId == _selectionRequest) {
        AppSnackbar.error(
          message: 'Unable to load staff attendance.',
        );
      }
    } finally {
      if (requestId == _selectionRequest) {
        isCalendarLoading.value = false;
      }
    }
  }

  Future<void> changeMonth(DateTime month) async {
    final staff = selectedStaff.value;
    final joinedDate = registrationDate.value;

    if (staff == null || joinedDate == null) return;

    final requestedMonth = DateTime(month.year, month.month);
    final firstAllowedMonth = DateTime(
      joinedDate.year,
      joinedDate.month,
    );

    final currentMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month,
    );

    if (requestedMonth.isBefore(firstAllowedMonth) ||
        requestedMonth.isAfter(currentMonth)) {
      return;
    }

    selectedMonth.value = requestedMonth;
    focusedDay.value = requestedMonth;

    await selectStaffForMonth(staff, requestedMonth);
  }

  Future<void> selectStaffForMonth(
    DomesticStaffModel staff,
    DateTime month,
  ) async {
    final staffId = staff.id;
    final flatId = selectedFlatId;

    if (staffId == null || flatId == null) return;

    final requestId = ++_selectionRequest;

    isCalendarLoading.value = true;
    isCalendarLoaded.value = false;
    attendanceByDay.clear();

    try {
      final minimumLoading = Future.delayed(
        const Duration(milliseconds: 500),
      );

      final result = await _apiService.getStaffCalendar(
        staffId: staffId,
        flatId: flatId,
        month: month.month,
        year: month.year,
      );

      await minimumLoading;

      if (requestId != _selectionRequest) return;

      final attendance = result['attendance'];

      if (attendance is List) {
        for (final item in attendance) {
          if (item is! Map) continue;

          final dateValue = DateTime.tryParse(
            item['attendanceDate']?.toString() ?? '',
          );

          if (dateValue == null) continue;

          final status = item['status']?.toString().toLowerCase();

          if (item['markedIn'] == true || status == 'present') {
            attendanceByDay[dateValue.toLocal().day] = 'present';
          } else if (status == 'absent') {
            attendanceByDay[dateValue.toLocal().day] = 'absent';
          }
        }
      }

      isCalendarLoaded.value = true;
    } catch (error) {
      debugPrint('Daily pass month loading error: $error');

      if (requestId == _selectionRequest) {
        AppSnackbar.error(
          message: 'Unable to load attendance for this month.',
        );
      }
    } finally {
      if (requestId == _selectionRequest) {
        isCalendarLoading.value = false;
      }
    }
  }

  void clearSelection() {
    _selectionRequest++;
    selectedStaff.value = null;
    registrationDate.value = null;
    attendanceByDay.clear();
    isCalendarLoading.value = false;
    isCalendarLoaded.value = false;
  }
}
