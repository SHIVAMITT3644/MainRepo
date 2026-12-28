import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../../flat/model/flat_model.dart';
import '../../flat/service/flat_api_service.dart';
import '../model/gate_pass_model.dart';
import '../service/gate_pass_api_service.dart';

class GatePassController extends GetxController {
  final GatePassApiService _gatePassApiService = GatePassApiService();
  final FlatApiService _flatApiService = FlatApiService();

  final visitorNameController = TextEditingController();
  final contactNumberController = TextEditingController();
  final visitPurposeController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;

  final RxList<FlatModel> flats = <FlatModel>[].obs;
  final RxList<GatePassModel> gatePasses = <GatePassModel>[].obs;
  final RxList<GatePassModel> pendingGatePasses =
      <GatePassModel>[].obs;

  final RxSet<String> updatingApprovalIds = <String>{}.obs;
  final RxInt selectedGatePassTab = 0.obs;
  final Rxn<FlatModel> selectedFlat = Rxn<FlatModel>();
  final Rxn<GatePassModel> createdGatePass = Rxn<GatePassModel>();

  final RxString selectedVisitorType = 'guest'.obs;
  final RxString selectedAccessLocation = 'flat'.obs;

  final RxInt validFor = 1.obs;

  final Rx<DateTime> visitDate = DateTime.now().obs;
  final Rx<TimeOfDay> startTime = TimeOfDay.now().obs;

  final List<Map<String, dynamic>> visitorCategories = [
    {
      'type': 'guest',
      'title': 'Guest',
      'subtitle': 'Friends & Family',
      'icon': Icons.people_alt_rounded,
    },
    {
      'type': 'driver',
      'title': 'Driver / Cab',
      'subtitle': 'Personal Driver',
      'icon': Icons.local_taxi_rounded,
    },
    {
      'type': 'delivery',
      'title': 'Delivery',
      'subtitle': 'Food & Parcels',
      'icon': Icons.delivery_dining_rounded,
    },
    {
      'type': 'technician',
      'title': 'Technician',
      'subtitle': 'Repair & Service',
      'icon': Icons.build_rounded,
    },
    {
      'type': 'worker',
      'title': 'Worker',
      'subtitle': 'Other Workers',
      'icon': Icons.engineering_rounded,
    },
  ];

  String get visitorNameLabel {
    switch (selectedVisitorType.value) {
      case 'guest':
        return 'Guest Name';
      case 'driver':
        return 'Driver Name';
      case 'technician':
        return 'Technician Name';
      case 'worker':
        return 'Worker Name';
      default:
        return 'Visitor Name';
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadGatePassData();
  }

  Future<void> loadGatePassData() async {
    isLoading.value = true;

    try {
      flats.value = await _flatApiService.getMyFlats();

      if (flats.isNotEmpty) {
        selectedFlat.value = flats.first;
      }

      await loadGatePassLists(showError: false);
    } catch (error) {
      AppSnackbar.error(
        message: 'Unable to load Gate Pass details.',
      );
      debugPrint('Gate Pass loading error: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadGatePassLists({
    bool showError = true,
  }) async {
    try {
      final results = await Future.wait([
        _gatePassApiService.getMyGatePasses(),
        _gatePassApiService.getPendingGatePassApprovals(),
      ]);

      gatePasses.assignAll(results[0]);
      pendingGatePasses.assignAll(results[1]);
    } catch (error) {
      debugPrint('Gate Pass list loading error: $error');

      if (showError) {
        AppSnackbar.error(
          message: 'Unable to refresh Gate Pass lists.',
        );
      }
    }
  }

  Future<bool> updateApproval({
    required GatePassModel pass,
    required String status,
  }) async {
    final passId = pass.id;

    if (passId == null || passId.isEmpty) {
      AppSnackbar.error(
        message: 'Invalid Gate Pass.',
      );
      return false;
    }

    if (status != 'approved' && status != 'rejected') {
      return false;
    }

    if (updatingApprovalIds.contains(passId)) {
      return false;
    }

    updatingApprovalIds.add(passId);

    try {
      await _gatePassApiService.updateGatePassApproval(
        gatePassId: passId,
        status: status,
      );

      await loadGatePassLists(showError: false);

      AppSnackbar.success(
        message: status == 'approved'
            ? 'Gate Pass approved successfully.'
            : 'Gate Pass rejected successfully.',
      );

      return true;
    } catch (error) {
      debugPrint('Gate Pass approval error: $error');

      AppSnackbar.error(
        message: 'Unable to update Gate Pass approval.',
      );

      return false;
    } finally {
      updatingApprovalIds.remove(passId);
    }
  }

  void selectVisitorType(String type) {
    if (type == 'delivery') return;

    selectedVisitorType.value = type;
    visitorNameController.clear();
    contactNumberController.clear();
  }

  void selectFlat(FlatModel? flat) {
    selectedFlat.value = flat;
  }

  void increaseValidity() {
    if (validFor.value < 72) {
      validFor.value++;
    }
  }

  void decreaseValidity() {
    if (validFor.value > 1) {
      validFor.value--;
    }
  }

  void setVisitDate(DateTime date) {
    visitDate.value = DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  void setStartTime(TimeOfDay time) {
    startTime.value = time;
  }

  String get formattedVisitDate {
    final date = visitDate.value;
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String get formattedStartTime {
    final time = startTime.value;
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  String get apiVisitDate {
    final date = visitDate.value;

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String get apiStartTime {
    final time = startTime.value;

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  Future<GatePassModel?> createGatePass() async {
    if (isCreating.value) return null;

    if (flats.isEmpty) {
      AppSnackbar.error(
        message: 'No assigned flat found.',
      );
      return null;
    }

    if (selectedFlat.value?.id == null) {
      AppSnackbar.error(
        message: 'Please select a flat.',
      );
      return null;
    }

    if (!formKey.currentState!.validate()) {
      return null;
    }

    isCreating.value = true;

    try {
      final gatePass = await _gatePassApiService.createGatePass(
        flatId: selectedFlat.value!.id!,
        visitorType: selectedVisitorType.value,
        visitorName: visitorNameController.text.trim(),
        contactNumber: contactNumberController.text.trim(),
        visitDate: apiVisitDate,
        startTime: apiStartTime,
        validFor: validFor.value,
        accessLocation: selectedAccessLocation.value,
        visitPurpose: visitPurposeController.text.trim(),
      );

      createdGatePass.value = gatePass;
      gatePasses.insert(0, gatePass);

      return gatePass;
    } catch (error) {
      AppSnackbar.error(
        message: error.toString(),
      );
      debugPrint('Gate Pass creation error: $error');
      return null;
    } finally {
      isCreating.value = false;
    }
  }

  @override
  void onClose() {
    visitorNameController.dispose();
    contactNumberController.dispose();
    visitPurposeController.dispose();
    super.onClose();
  }
}
