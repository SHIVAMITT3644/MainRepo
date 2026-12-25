
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/society_model.dart';

class SocietyService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<Society?> getSocietyById(String societyId) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.societies}/$societyId',
    );

    final societyResponse = SocietyResponse.fromJson(
      Map<String, dynamic>.from(response),
    );

    return societyResponse.data;
  }
}
