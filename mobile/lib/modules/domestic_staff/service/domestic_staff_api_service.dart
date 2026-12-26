import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/domestic_staff_model.dart';

class DomesticStaffApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<DomesticStaffModel>> getStaff(String flatId) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.domesticStaff}/by-flat/$flatId',
    );

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid domestic staff response.');
    }

    return (response['data'] as List)
        .map(
          (item) =>
              DomesticStaffModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<DomesticStaffModel> addStaff({
    required String flatId,
    required String name,
    required String mobileNumber,
    required String workType,
    required DateTime joinedAt,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.domesticStaff,
      body: {
        'flatId': flatId,
        'name': name.trim(),
        'mobileNumber': mobileNumber.trim(),
        'workType': workType.trim(),
        'joinedAt': joinedAt.toIso8601String(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid add domestic staff response.');
    }

    return DomesticStaffModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<DomesticStaffModel> updateStaff({
    required String id,
    required String name,
    required String mobileNumber,
    required String workType,
    required DateTime joinedAt,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.domesticStaff}/$id',
      body: {
        'name': name.trim(),
        'mobileNumber': mobileNumber.trim(),
        'workType': workType.trim(),
        'joinedAt': joinedAt.toIso8601String(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid update domestic staff response.');
    }

    return DomesticStaffModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<void> deleteStaff(String id) async {
    await _apiClient.apiDelete('${ApiEndpoints.domesticStaff}/$id');
  }
}
