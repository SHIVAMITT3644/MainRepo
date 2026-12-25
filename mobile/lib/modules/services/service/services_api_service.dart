
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/service_model.dart';

class ServicesApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<ServiceModel>> getServices(String societyId) async {
    final response = await _apiClient.apiGet(
      ApiEndpoints.services,
      query: {
        'societyId': societyId,
      },
    );

    final List<dynamic> servicesJson = response['data'] ?? [];

    return servicesJson
        .map((json) => ServiceModel.fromJson(json))
        .toList();
  }
}
