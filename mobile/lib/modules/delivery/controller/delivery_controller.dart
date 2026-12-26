import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../flat/model/flat_model.dart';
import '../../flat/service/flat_api_service.dart';
import '../model/delivery_model.dart';
import '../service/delivery_api_service.dart';
import '../../../common/utils/app_snackbar.dart';

class DeliveryController extends GetxController {
  final DeliveryApiService _deliveryApiService = DeliveryApiService();
  final FlatApiService _flatApiService = FlatApiService();

  final companyNameController = TextEditingController();
  final orderIdController = TextEditingController();
  final otpController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  final RxList<FlatModel> flats = <FlatModel>[].obs;
  final RxList<DeliveryModel> deliveries = <DeliveryModel>[].obs;

  final Rxn<FlatModel> selectedFlat = Rxn<FlatModel>();
  final RxString selectedCompanyName = ''.obs;

  final isLoading = false.obs;
  final isCreating = false.obs;
  final isUpdatingOtp = false.obs;

  final List<Map<String, dynamic>> popularCompanies = [
    {
      'name': 'Amazon',
      'icon': Icons.shopping_bag_rounded,
    },
    {
      'name': 'Flipkart',
      'icon': Icons.shopping_cart_rounded,
    },
    {
      'name': 'Swiggy',
      'icon': Icons.delivery_dining_rounded,
    },
    {
      'name': 'Zomato',
      'icon': Icons.restaurant_rounded,
    },
  ];

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;

    try {
      final results = await Future.wait([
        _flatApiService.getMyFlats(),
        _deliveryApiService.getMyDeliveries(),
      ]);

      flats.assignAll(results[0] as List<FlatModel>);
      deliveries.assignAll(results[1] as List<DeliveryModel>);

      if (flats.length == 1) {
        selectedFlat.value = flats.first;
      }
    } catch (error) {
      AppSnackbar.error(
        message: 'Unable to load delivery information.',
      );
      debugPrint('Delivery initial loading error: $error');
    } finally {
      isLoading.value = false;
    }
  }

  void selectCompany(String companyName) {
    companyNameController.text = companyName;
    selectedCompanyName.value = companyName;
  }

  void selectFlat(FlatModel? flat) {
    selectedFlat.value = flat;
  }

  Future<DeliveryModel?> createDelivery() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return null;
    }

    if (selectedFlat.value?.id == null) {
      AppSnackbar.error(
        message: 'Please select a destination flat.',
      );
      return null;
    }

    isCreating.value = true;

    try {
      final delivery = await _deliveryApiService.createDelivery(
        flatId: selectedFlat.value!.id!,
        companyName: companyNameController.text.trim(),
        orderId: orderIdController.text.trim(),
        otp: otpController.text.trim().isEmpty
            ? null
            : otpController.text.trim(),
      );

      await getMyDeliveries();

      AppSnackbar.success(
        message: 'Delivery created successfully.',
      );

      return delivery;
    } catch (error) {
      AppSnackbar.error(
        message: error.toString(),
      );
      debugPrint('Delivery creation error: $error');
      return null;
    } finally {
      isCreating.value = false;
    }
  }

  Future<void> getMyDeliveries() async {
    try {
      final result = await _deliveryApiService.getMyDeliveries();
      deliveries.assignAll(result);
    } catch (error) {
      debugPrint('Delivery history loading error: $error');
      AppSnackbar.error(
        message: 'Unable to refresh deliveries.',
      );
    }
  }

  Future<bool> updateDeliveryOtp({
    required String deliveryId,
    required String otp,
  }) async {
    isUpdatingOtp.value = true;

    try {
      final updatedDelivery =
          await _deliveryApiService.updateDeliveryOtp(
        deliveryId: deliveryId,
        otp: otp,
      );

      final index = deliveries.indexWhere(
        (delivery) => delivery.id == deliveryId,
      );

      if (index != -1) {
        deliveries[index] = updatedDelivery;
      }

      AppSnackbar.success(
        message: 'Delivery OTP updated successfully.',
      );

      return true;
    } catch (error) {
      AppSnackbar.error(
        message: error.toString(),
      );
      debugPrint('Delivery OTP update error: $error');
      return false;
    } finally {
      isUpdatingOtp.value = false;
    }
  }

  void clearForm() {
    companyNameController.clear();
    selectedCompanyName.value = '';
    orderIdController.clear();
    otpController.clear();
    formKey.currentState?.reset();
  }

  @override
  void onClose() {
    companyNameController.dispose();
    orderIdController.dispose();
    otpController.dispose();
    super.onClose();
  }
}
