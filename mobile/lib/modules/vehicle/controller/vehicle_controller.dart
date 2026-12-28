import '../../../common/services/session_service.dart';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/vehicle_model.dart';
import '../service/vehicle_api_service.dart';

class VehicleController extends GetxController {
  final SessionService _sessionService = Get.find<SessionService>();
  final VehicleApiService _apiService = VehicleApiService();

  final RxList<VehicleModel> vehicles = <VehicleModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  Future<void> loadVehicles(String? flatId) async {
    if (isClosed || !_sessionService.isLoggedIn) return;

    if (flatId == null || flatId.isEmpty) {
      vehicles.clear();
      return;
    }

    try {
      isLoading.value = true;

      final result = await _apiService.getVehicles(flatId);

      if (isClosed || !_sessionService.isLoggedIn) return;

      vehicles.assignAll(result);
      debugPrint('VEHICLES LOADED: ${vehicles.length}');
    } catch (e) {
      if (isClosed || !_sessionService.isLoggedIn) return;

      debugPrint('VEHICLES ERROR: $e');
      AppSnackbar.error(message: e.toString());
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<bool> addVehicle({
    required String flatId,
    required String vehicleType,
    required String vehicleNumber,
    required String brand,
    required String model,
    required String colour,
  }) async {
    try {
      isSaving.value = true;

      final vehicle = await _apiService.addVehicle(
        flatId: flatId,
        vehicleType: vehicleType,
        vehicleNumber: vehicleNumber,
        brand: brand,
        model: model,
        colour: colour,
      );

      vehicles.add(vehicle);

      AppSnackbar.success(message: 'Vehicle added successfully.');

      return true;
    } catch (e) {
      debugPrint('ADD VEHICLE ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateVehicle({
    required String id,
    required String vehicleType,
    required String vehicleNumber,
    required String brand,
    required String model,
    required String colour,
  }) async {
    try {
      isSaving.value = true;

      final updatedVehicle = await _apiService.updateVehicle(
        id: id,
        vehicleType: vehicleType,
        vehicleNumber: vehicleNumber,
        brand: brand,
        model: model,
        colour: colour,
      );

      final index = vehicles.indexWhere((vehicle) => vehicle.id == id);

      if (index != -1) {
        vehicles[index] = updatedVehicle;
        vehicles.refresh();
      }

      AppSnackbar.success(message: 'Vehicle updated successfully.');

      return true;
    } catch (e) {
      debugPrint('UPDATE VEHICLE ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      await _apiService.deleteVehicle(id);

      vehicles.removeWhere((vehicle) => vehicle.id == id);

      AppSnackbar.success(message: 'Vehicle deleted successfully.');

      return true;
    } catch (e) {
      debugPrint('DELETE VEHICLE ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    }
  }
}
