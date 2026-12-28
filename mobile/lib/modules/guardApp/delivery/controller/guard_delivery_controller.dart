import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/utils/app_snackbar.dart';
import '../../../delivery/model/delivery_model.dart';
import '../../../delivery/service/delivery_api_service.dart';

class GuardDeliveryController extends GetxController {
  final DeliveryApiService _deliveryApiService = DeliveryApiService();

  final searchController = TextEditingController();

  final RxList<DeliveryModel> deliveries = <DeliveryModel>[].obs;

  final RxInt selectedTabIndex = 0.obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool hasLoadedOnce = false.obs;
  final RxString updatingDeliveryId = ''.obs;

  List<DeliveryModel> get upcomingDeliveries {
    return _filterDeliveries('upcoming');
  }

  List<DeliveryModel> get atGateDeliveries {
    return _filterDeliveries('at_gate');
  }

  List<DeliveryModel> _filterDeliveries(String status) {
    final query = searchQuery.value.trim().toLowerCase();

    return deliveries.where((delivery) {
      if (delivery.deliveryStatus != status) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      return (delivery.orderId ?? '').toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadDeliveries();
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

  Future<void> loadDeliveries() async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final result = await _deliveryApiService.getGuardDeliveries();
      deliveries.assignAll(result);
    } catch (error) {
      debugPrint('Guard delivery loading error: $error');

      AppSnackbar.error(
        message: 'Unable to load deliveries. Please try again.',
      );
    } finally {
      isLoading.value = false;
      hasLoadedOnce.value = true;
    }
  }

  Future<bool> updateDeliveryStatus({
    required DeliveryModel delivery,
    required String status,
  }) async {
    final deliveryId = delivery.id;

    if (deliveryId == null || deliveryId.isEmpty) {
      AppSnackbar.error(message: 'Invalid delivery information.');
      return false;
    }

    if (updatingDeliveryId.value.isNotEmpty) {
      return false;
    }

    updatingDeliveryId.value = deliveryId;

    try {
      final updatedDelivery = await _deliveryApiService.updateDeliveryStatus(
        deliveryId: deliveryId,
        status: status,
      );

      final index = deliveries.indexWhere((item) => item.id == deliveryId);

      if (index != -1) {
        deliveries[index] = updatedDelivery;
      } else {
        await loadDeliveries();
      }

      AppSnackbar.success(
        message: status == 'at_gate'
            ? 'Delivery marked At Gate successfully.'
            : 'Delivery marked as Delivered successfully.',
      );

      return true;
    } catch (error) {
      debugPrint('Guard delivery status update error: $error');

      AppSnackbar.error(message: error.toString());

      return false;
    } finally {
      updatingDeliveryId.value = '';
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
