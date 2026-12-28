import 'package:get/get.dart';

import '../../../../api/api_client.dart';
import '../../../../api/api_endpoints.dart';

class GuardAttendanceApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<Map<String, dynamic>> checkIn({
    required String flatId,
    required String staffId,
  }) async {
    final response = await _apiClient.apiPost(
      '${ApiEndpoints.staffAttendance}/check-in',
      body: {'flatId': flatId, 'staffId': staffId},
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid staff check-in response.');
    }

    return Map<String, dynamic>.from(response['data']);
  }

  Future<Map<String, dynamic>> checkOut(String attendanceId) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.staffAttendance}/$attendanceId/check-out',
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid staff check-out response.');
    }

    return Map<String, dynamic>.from(response['data']);
  }
}
