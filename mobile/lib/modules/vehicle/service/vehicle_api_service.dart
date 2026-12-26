import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/vehicle_model.dart';

class VehicleApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<VehicleModel>> getAllVehicles() async {
    final response = await _apiClient.apiGet(ApiEndpoints.vehicles);

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid vehicles response.');
    }

    return (response['data'] as List)
        .map((item) => VehicleModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<VehicleModel>> getVehicles(String flatId) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.vehicles}/by-flat/$flatId',
    );

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid vehicles response.');
    }

    return (response['data'] as List)
        .map((item) => VehicleModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<VehicleModel> addVehicle({
    required String flatId,
    required String vehicleType,
    required String vehicleNumber,
    required String brand,
    required String model,
    required String colour,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.vehicles,
      body: {
        'flatId': flatId,
        'vehicleType': vehicleType,
        'vehicleNumber': vehicleNumber.trim().toUpperCase(),
        'brand': brand.trim(),
        'model': model.trim(),
        'colour': colour.trim(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid add vehicle response.');
    }

    return VehicleModel.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<VehicleModel> updateVehicle({
    required String id,
    required String vehicleType,
    required String vehicleNumber,
    required String brand,
    required String model,
    required String colour,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.vehicles}/$id',
      body: {
        'vehicleType': vehicleType,
        'vehicleNumber': vehicleNumber.trim().toUpperCase(),
        'brand': brand.trim(),
        'model': model.trim(),
        'colour': colour.trim(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid update vehicle response.');
    }

    return VehicleModel.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<void> deleteVehicle(String id) async {
    await _apiClient.apiDelete('${ApiEndpoints.vehicles}/$id');
  }
}
