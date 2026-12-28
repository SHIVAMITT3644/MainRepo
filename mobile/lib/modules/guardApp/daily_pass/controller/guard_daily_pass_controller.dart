import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../../common/services/session_service.dart';
import '../../../../common/utils/app_snackbar.dart';
import '../../../flat/model/flat_model.dart';
import '../../../flat/service/flat_api_service.dart';
import '../../../domestic_staff/model/domestic_staff_model.dart';
import '../../../domestic_staff/service/domestic_staff_api_service.dart';
import '../model/guard_attendance_model.dart';
import '../service/guard_attendance_api_service.dart';

class GuardDailyPassController extends GetxController {
  final FlatApiService _flatApiService = FlatApiService();
  final DomesticStaffApiService _domesticStaffApiService =
      DomesticStaffApiService();
  final GuardAttendanceApiService _attendanceApiService =
      GuardAttendanceApiService();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final RxBool isLoading = false.obs;
  final RxBool hasLoadedOnce = false.obs;
  final RxSet<String> markingStaffIds = <String>{}.obs;
  final RxSet<String> checkingOutAttendanceIds = <String>{}.obs;

  final RxList<FlatModel> flatsWithStaff = <FlatModel>[].obs;
  final RxMap<String, List<DomesticStaffModel>> staffByFlat =
      <String, List<DomesticStaffModel>>{}.obs;
  final RxList<GuardAttendanceModel> checkedInStaff =
      <GuardAttendanceModel>[].obs;

  final RxString searchQuery = ''.obs;

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String get _storageKey {
    final societyId = Get.find<SessionService>().societyId ?? 'unknown';
    return 'guard_daily_attendance_$societyId';
  }

  List<FlatModel> get filteredFlats {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) return flatsWithStaff.toList();

    return flatsWithStaff.where((flat) {
      return flat.displayName.toLowerCase().contains(query);
    }).toList();
  }

  List<DomesticStaffModel> staffForFlat(String? flatId) {
    if (flatId == null) return [];
    return staffByFlat[flatId] ?? [];
  }

  bool isAttendanceMarked(String? staffId) {
    if (staffId == null) return false;

    return checkedInStaff.any((item) => item.staff?.id == staffId);
  }

  bool isStaffLoading(String? staffId) {
    return staffId != null && markingStaffIds.contains(staffId);
  }

  bool isCheckingOut(String? attendanceId) {
    return attendanceId != null && checkingOutAttendanceIds.contains(attendanceId);
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  Map<String, dynamic> _flatToJson(FlatModel flat) {
    return {
      '_id': flat.id,
      'societyId': flat.societyId,
      'ownerId': flat.ownerId,
      'blockNumber': flat.blockNumber,
      'flatNumber': flat.flatNumber,
      'bhkType': flat.bhkType,
      'status': flat.status,
    };
  }

  Map<String, dynamic> _staffToJson(DomesticStaffModel staff) {
    return {
      '_id': staff.id,
      'societyId': staff.societyId,
      'flatId': staff.flatId,
      'name': staff.name,
      'mobileNumber': staff.mobileNumber,
      'workType': staff.workType,
      'joinedAt': staff.joinedAt?.toIso8601String(),
      'createdAt': staff.createdAt?.toIso8601String(),
      'updatedAt': staff.updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> _attendanceToJson(GuardAttendanceModel attendance) {
    return {
      '_id': attendance.id,
      'flatId': attendance.flat == null ? null : _flatToJson(attendance.flat!),
      'staffId': attendance.staff == null
          ? null
          : _staffToJson(attendance.staff!),
      'entryTime': attendance.entryTime?.toIso8601String(),
      'exitTime': attendance.exitTime?.toIso8601String(),
      'markedIn': attendance.markedIn,
      'markedOut': attendance.markedOut,
    };
  }

  Future<void> _restoreTodayAttendance() async {
    try {
      final savedData = await _storage.read(key: _storageKey);

      if (savedData == null || savedData.isEmpty) {
        checkedInStaff.clear();
        return;
      }

      final decoded = jsonDecode(savedData);

      if (decoded is! Map || decoded['date'] != _todayKey) {
        checkedInStaff.clear();
        await _storage.delete(key: _storageKey);
        return;
      }

      final records = decoded['records'];

      if (records is! List) {
        checkedInStaff.clear();
        return;
      }

      checkedInStaff.assignAll(
        records
            .whereType<Map>()
            .map(
              (record) => GuardAttendanceModel.fromJson(
                Map<String, dynamic>.from(record),
              ),
            )
            .toList(),
      );
    } catch (error) {
      checkedInStaff.clear();
    }
  }

  Future<void> _saveTodayAttendance() async {
    try {
      final data = {
        'date': _todayKey,
        'records': checkedInStaff.map(_attendanceToJson).toList(),
      };

      await _storage.write(key: _storageKey, value: jsonEncode(data));
    } catch (error) {
      AppSnackbar.error(
        title: 'Storage Error',
        message: 'Unable to save today\'s attendance locally.',
      );
    }
  }

  Future<void> loadData() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      await _restoreTodayAttendance();

      final flats = await _flatApiService.getMyFlats();

      final results = await Future.wait(
        flats.map((flat) async {
          final flatId = flat.id;

          if (flatId == null || flatId.isEmpty) {
            return MapEntry<String, List<DomesticStaffModel>>(
              '',
              <DomesticStaffModel>[],
            );
          }

          try {
            final staff = await _domesticStaffApiService.getStaff(flatId);
            return MapEntry(flatId, staff);
          } catch (_) {
            return MapEntry<String, List<DomesticStaffModel>>(
              flatId,
              <DomesticStaffModel>[],
            );
          }
        }),
      );

      staffByFlat.clear();
      flatsWithStaff.clear();

      for (final result in results) {
        if (result.key.isNotEmpty) {
          staffByFlat[result.key] = result.value;
        }
      }

      for (final flat in flats) {
        final flatId = flat.id;

        if (flatId != null &&
            flatId.isNotEmpty &&
            (staffByFlat[flatId]?.isNotEmpty ?? false)) {
          flatsWithStaff.add(flat);
        }
      }
    } catch (error) {
      AppSnackbar.error(
        title: 'Unable to Load Daily Pass',
        message: 'Could not load flats. Please try again.',
      );
    } finally {
      isLoading.value = false;
      hasLoadedOnce.value = true;
    }
  }

  Future<void> checkIn({
    required FlatModel flat,
    required DomesticStaffModel staff,
  }) async {
    final flatId = flat.id;
    final staffId = staff.id;

    if (flatId == null ||
        flatId.isEmpty ||
        staffId == null ||
        staffId.isEmpty) {
      AppSnackbar.error(message: 'Flat or staff details are unavailable.');
      return;
    }

    if (markingStaffIds.contains(staffId)) return;

    if (isAttendanceMarked(staffId)) {
      AppSnackbar.error(message: 'Attendance is already marked for today.');
      return;
    }

    markingStaffIds.add(staffId);

    try {
      final response = await _attendanceApiService.checkIn(
        flatId: flatId,
        staffId: staffId,
      );

      final attendance = GuardAttendanceModel.fromJson(
        response,
        fallbackFlat: flat,
        fallbackStaff: staff,
      );

      checkedInStaff.insert(0, attendance);
      await _saveTodayAttendance();

      AppSnackbar.success(message: 'Check-in marked successfully.');
    } catch (error) {
      AppSnackbar.error(
        title: 'Check-in Failed',
        message: 'Unable to mark attendance. Please try again.',
      );
    } finally {
      markingStaffIds.remove(staffId);
    }
  }

  Future<void> checkOut(GuardAttendanceModel attendance) async {
    final attendanceId = attendance.id;

    if (attendanceId == null || attendanceId.isEmpty) {
      AppSnackbar.error(message: 'Attendance record ID is unavailable.');
      return;
    }

    if (checkingOutAttendanceIds.contains(attendanceId)) return;

    checkingOutAttendanceIds.add(attendanceId);

    try {
      final response = await _attendanceApiService.checkOut(attendanceId);

      final updated = GuardAttendanceModel.fromJson(
        response,
        fallbackFlat: attendance.flat,
        fallbackStaff: attendance.staff,
      );

      final index = checkedInStaff.indexWhere(
        (item) => item.id == attendanceId,
      );

      if (index != -1) {
        checkedInStaff[index] = attendance.copyWith(
          exitTime: updated.exitTime,
          markedOut: updated.markedOut ?? true,
        );

        await _saveTodayAttendance();
      }

      AppSnackbar.success(message: 'Check-out marked successfully.');
    } catch (error) {
      AppSnackbar.error(
        title: 'Check-out Failed',
        message: 'Unable to mark checkout. Please try again.',
      );
    } finally {
      checkingOutAttendanceIds.remove(attendanceId);
    }
  }
}
