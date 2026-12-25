import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/domestic_staff_model.dart';
import '../service/domestic_staff_api_service.dart';

class DomesticStaffController extends GetxController {
  final DomesticStaffApiService _apiService = DomesticStaffApiService();

  final RxList<DomesticStaffModel> staffMembers = <DomesticStaffModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  Future<void> loadStaff(String? flatId) async {
    if (flatId == null || flatId.isEmpty) {
      staffMembers.clear();
      return;
    }

    try {
      isLoading.value = true;

      final staff = await _apiService.getStaff(flatId);
      staffMembers.assignAll(staff);
    } catch (error) {
      debugPrint('Load domestic staff error: $error');
      AppSnackbar.error(message: 'Unable to load domestic staff.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addStaff({
    required String flatId,
    required String name,
    required String mobileNumber,
    required String workType,
    required DateTime joinedAt,
  }) async {
    try {
      isSaving.value = true;

      final staff = await _apiService.addStaff(
        flatId: flatId,
        name: name,
        mobileNumber: mobileNumber,
        workType: workType,
        joinedAt: joinedAt,
      );

      staffMembers.add(staff);
      AppSnackbar.success(message: 'Domestic staff added successfully.');
      return true;
    } catch (error) {
      debugPrint('Add domestic staff error: $error');
      AppSnackbar.error(message: 'Unable to add domestic staff.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateStaff({
    required String id,
    required String name,
    required String mobileNumber,
    required String workType,
    required DateTime joinedAt,
  }) async {
    try {
      isSaving.value = true;

      final updatedStaff = await _apiService.updateStaff(
        id: id,
        name: name,
        mobileNumber: mobileNumber,
        workType: workType,
        joinedAt: joinedAt,
      );

      final index = staffMembers.indexWhere((staff) => staff.id == id);

      if (index != -1) {
        staffMembers[index] = updatedStaff;
      }

      staffMembers.refresh();

      AppSnackbar.success(message: 'Domestic staff updated successfully.');
      return true;
    } catch (error) {
      debugPrint('Update domestic staff error: $error');
      AppSnackbar.error(message: 'Unable to update domestic staff.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteStaff(String id) async {
    try {
      await _apiService.deleteStaff(id);

      staffMembers.removeWhere((staff) => staff.id == id);

      AppSnackbar.success(message: 'Domestic staff deleted successfully.');
      return true;
    } catch (error) {
      debugPrint('Delete domestic staff error: $error');
      AppSnackbar.error(message: 'Unable to delete domestic staff.');
      return false;
    }
  }
}
