import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';

class StaffAttendanceApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<Map<String, dynamic>> getStaffCalendar({
    required String staffId,
    required String flatId,
    required int month,
    required int year,
  }) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.staffAttendance}/calendar',
      query: {
        'staffId': staffId,
        'flatId': flatId,
        'month': month.toString(),
        'year': year.toString(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid staff attendance response.');
    }

    return Map<String, dynamic>.from(response['data']);
  }
}
