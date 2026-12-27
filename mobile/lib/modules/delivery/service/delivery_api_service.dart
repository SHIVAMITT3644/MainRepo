import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/delivery_model.dart';

class DeliveryApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<DeliveryModel> createDelivery({
    required String flatId,
    required String companyName,
    required String orderId,
    String? otp,
    String? deliveryPersonName,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.deliveries,
      body: {
        'flatId': flatId,
        'companyName': companyName,
        'orderId': orderId,
        'deliveryPersonName': deliveryPersonName,
        'otp': otp,
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Delivery creation response.');
    }

    return DeliveryModel.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<List<DeliveryModel>> getMyDeliveries() async {
    final response = await _apiClient.apiGet(ApiEndpoints.myDeliveries);

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid Delivery history response.');
    }

    final List<dynamic> data = response['data'];

    return data
        .map((item) => DeliveryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<DeliveryModel> updateDeliveryOtp({
    required String deliveryId,
    required String otp,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.deliveries}/$deliveryId/otp',
      body: {'otp': otp},
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Delivery OTP response.');
    }

    return DeliveryModel.fromJson(Map<String, dynamic>.from(response['data']));
  }

  Future<List<DeliveryModel>> getGuardDeliveries() async {
    final response = await _apiClient.apiGet(ApiEndpoints.deliveries);

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid Guard Delivery response.');
    }

    final List<dynamic> data = response['data'];

    return data
        .map((item) => DeliveryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<DeliveryModel> updateDeliveryStatus({
    required String deliveryId,
    required String status,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.deliveries}/$deliveryId/status',
      body: {'status': status},
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Delivery status response.');
    }

    return DeliveryModel.fromJson(Map<String, dynamic>.from(response['data']));
  }
}
