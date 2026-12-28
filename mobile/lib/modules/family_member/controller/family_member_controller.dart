import '../../../common/services/session_service.dart';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/family_member_model.dart';
import '../service/family_member_api_service.dart';

class FamilyMemberController extends GetxController {
  final SessionService _sessionService = Get.find<SessionService>();
  final FamilyMemberApiService _apiService = FamilyMemberApiService();

  final RxList<FamilyMemberModel> familyMembers = <FamilyMemberModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  Future<void> loadFamilyMembers(String? flatId) async {
    if (isClosed || !_sessionService.isLoggedIn) return;

    if (flatId == null || flatId.isEmpty) {
      familyMembers.clear();
      return;
    }

    try {
      isLoading.value = true;

      final result = await _apiService.getFamilyMembers(flatId);

      if (isClosed || !_sessionService.isLoggedIn) return;

      familyMembers.assignAll(result);
      debugPrint('FAMILY MEMBERS LOADED: ${familyMembers.length}');
    } catch (e) {
      if (isClosed || !_sessionService.isLoggedIn) return;

      debugPrint('FAMILY MEMBERS ERROR: $e');
      AppSnackbar.error(message: e.toString());
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<bool> addFamilyMember({
    required String flatId,
    required String name,
    required String relationWithOwner,
    required DateTime dateOfBirth,
    required String gender,
    String? mobileNumber,
  }) async {
    try {
      isSaving.value = true;

      final member = await _apiService.addFamilyMember(
        flatId: flatId,
        name: name,
        relationWithOwner: relationWithOwner,
        dateOfBirth: dateOfBirth,
        gender: gender,
        mobileNumber: mobileNumber,
      );

      debugPrint('FAMILY MEMBER MODEL CREATED: ${member.id}');

      familyMembers.add(member);

      debugPrint('FAMILY MEMBER ADDED TO LIST');

      AppSnackbar.success(message: 'Family member added successfully.');

      return true;
    } catch (e) {
      debugPrint('ADD FAMILY MEMBER ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateFamilyMember({
    required String id,
    required String name,
    required String relationWithOwner,
    required DateTime dateOfBirth,
    required String gender,
    String? mobileNumber,
  }) async {
    try {
      isSaving.value = true;

      final updatedMember = await _apiService.updateFamilyMember(
        id: id,
        name: name,
        relationWithOwner: relationWithOwner,
        dateOfBirth: dateOfBirth,
        gender: gender,
        mobileNumber: mobileNumber,
      );

      final index = familyMembers.indexWhere((member) => member.id == id);

      if (index != -1) {
        familyMembers[index] = updatedMember;
        familyMembers.refresh();
      }

      AppSnackbar.success(message: 'Family member updated successfully.');

      return true;
    } catch (e) {
      debugPrint('UPDATE FAMILY MEMBER ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteFamilyMember(String id) async {
    try {
      await _apiService.deleteFamilyMember(id);

      familyMembers.removeWhere((member) => member.id == id);

      AppSnackbar.success(message: 'Family member deleted successfully.');

      return true;
    } catch (e) {
      debugPrint('DELETE FAMILY MEMBER ERROR: $e');
      AppSnackbar.error(message: e.toString());
      return false;
    }
  }
}
