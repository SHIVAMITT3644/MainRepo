import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/utils/app_snackbar.dart';
import '../../dashboard_guard/model/guard_gate_pass_model.dart';
import '../../dashboard_guard/service/guard_gate_pass_api_service.dart';

class GuardGatePassController extends GetxController {
  final GuardGatePassApiService _apiService = GuardGatePassApiService();

  final searchController = TextEditingController();

  final RxList<GuardGatePassModel> gatePasses = <GuardGatePassModel>[].obs;
  final RxInt selectedTabIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString updatingPassId = ''.obs;

  List<GuardGatePassModel> get checkInPasses {
    return gatePasses.where((pass) {
      return pass.checkedIn == true && pass.gatePassStatus == 'active';
    }).toList();
  }

  List<GuardGatePassModel> get allGatePasses {
    final query = searchQuery.value.trim();

    return gatePasses.where((pass) {
      if (pass.gatePassStatus == 'expired' || pass.checkedIn == true) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      return (pass.passcode ?? '').contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadGatePasses();
  }

  void selectTab(int index) {
    selectedTabIndex.value = index;
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  Future<void> loadGatePasses() async {
    isLoading.value = true;

    try {
      final result = await _apiService.getAllGatePasses();
      gatePasses.assignAll(result);
    } catch (error) {
      debugPrint('Guard Gate Pass loading error: $error');

      AppSnackbar.error(
        message: 'Unable to load Gate Passes. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> checkIn(GuardGatePassModel pass) async {
    if (pass.approvalStatus != 'approved') {
      AppSnackbar.error(message: 'Approval is required before check-in.');
      return false;
    }

    return _updatePass(pass, action: 'check-in');
  }

  Future<bool> checkOut(GuardGatePassModel pass) async {
    return _updatePass(pass, action: 'check-out');
  }

  Future<bool> _updatePass(
    GuardGatePassModel pass, {
    required String action,
  }) async {
    final passId = pass.id;

    if (passId == null || passId.isEmpty) {
      AppSnackbar.error(message: 'Invalid Gate Pass information.');
      return false;
    }

    if (updatingPassId.value.isNotEmpty) {
      return false;
    }

    updatingPassId.value = passId;

    try {
      final updatedPass = action == 'check-in'
          ? await _apiService.markEntry(passId)
          : await _apiService.checkOut(passId);

      final index = gatePasses.indexWhere((item) => item.id == passId);

      if (index != -1) {
        gatePasses[index] = updatedPass;
      } else {
        await loadGatePasses();
      }

      AppSnackbar.success(
        message: action == 'check-in'
            ? 'Visitor checked in successfully.'
            : 'Visitor checked out successfully.',
      );

      return true;
    } catch (error) {
      debugPrint('Guard Gate Pass $action error: $error');
      AppSnackbar.error(message: error.toString());
      return false;
    } finally {
      updatingPassId.value = '';
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
