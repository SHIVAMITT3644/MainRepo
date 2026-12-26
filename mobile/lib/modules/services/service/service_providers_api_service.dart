
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/service_provider_model.dart';

class ServiceProvidersApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<ServiceProviderModel>> getServiceProviders({
    required String societyId,
    required String serviceId,
  }) async {
    final response = await _apiClient.apiGet(
      ApiEndpoints.serviceProviders,
      query: {
        'societyId': societyId,
        'serviceId': serviceId,
      },
    );

    final List<dynamic> data = response['data'] ?? [];

    return data
        .map(
          (item) => ServiceProviderModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }


  Future<ServiceProviderModel> submitRating({
    required String providerId,
    required String societyId,
    required String flatId,
    required int rating,
    String? review,
  }) async {
    final response = await _apiClient.apiPost(
      '${ApiEndpoints.serviceProviders}/$providerId/ratings',
      body: {
        'societyId': societyId,
        'flatId': flatId,
        'rating': rating,
        'review': review,
      },
    );

    return ServiceProviderModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

}
