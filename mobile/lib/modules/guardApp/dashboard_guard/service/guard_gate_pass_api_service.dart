import 'package:get/get.dart';

import '../../../../api/api_client.dart';
import '../../../../api/api_endpoints.dart';
import '../model/guard_gate_pass_model.dart';

class GuardGatePassApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<GuardGatePassModel>> getAllGatePasses() async {
    final response = await _apiClient.apiGet(ApiEndpoints.gatePasses);

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid Gate Pass list response.');
    }

    return (response['data'] as List)
        .whereType<Map>()
        .map(
          (item) =>
              GuardGatePassModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<GuardGatePassModel> searchGatePass(String passcode) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.gatePasses}/search',
      query: {'passcode': passcode},
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Gate Pass search response.');
    }

    return GuardGatePassModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<GuardGatePassModel> markEntry(String passId) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.gatePasses}/$passId/check-in',
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Gate Pass entry response.');
    }

    return GuardGatePassModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<GuardGatePassModel> checkOut(String passId) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.gatePasses}/$passId/check-out',
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Gate Pass checkout response.');
    }

    return GuardGatePassModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }
}
