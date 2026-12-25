import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/family_member_model.dart';

class FamilyMemberApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<FamilyMemberModel>> getFamilyMembers(String flatId) async {
    final response = await _apiClient.apiGet(
      '${ApiEndpoints.familyMembers}/by-flat/$flatId',
    );

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid family members response.');
    }

    return (response['data'] as List)
        .map(
          (item) => FamilyMemberModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<FamilyMemberModel> addFamilyMember({
    required String flatId,
    required String name,
    required String relationWithOwner,
    required DateTime dateOfBirth,
    required String gender,
    String? mobileNumber,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.familyMembers,
      body: {
        'flatId': flatId,
        'name': name,
        'relationWithOwner': relationWithOwner,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'mobileNumber': mobileNumber == null || mobileNumber.trim().isEmpty
            ? null
            : mobileNumber.trim(),
      },
    );
    debugPrint('ADD FAMILY MEMBER RESPONSE: $response');

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid add family member response.');
    }

    return FamilyMemberModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<FamilyMemberModel> updateFamilyMember({
    required String id,
    required String name,
    required String relationWithOwner,
    required DateTime dateOfBirth,
    required String gender,
    String? mobileNumber,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.familyMembers}/$id',
      body: {
        'name': name,
        'relationWithOwner': relationWithOwner,
        'dateOfBirth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'mobileNumber': mobileNumber == null || mobileNumber.trim().isEmpty
            ? null
            : mobileNumber.trim(),
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid update family member response.');
    }

    return FamilyMemberModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<void> deleteFamilyMember(String id) async {
    await _apiClient.apiDelete('${ApiEndpoints.familyMembers}/$id');
  }
}
