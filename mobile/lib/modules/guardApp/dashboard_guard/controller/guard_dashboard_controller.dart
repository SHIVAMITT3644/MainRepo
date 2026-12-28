import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../../api/api_client.dart';
import '../model/guard_gate_pass_model.dart';
import '../service/guard_gate_pass_api_service.dart';

class GuardDashboardController extends GetxController {
  final GuardGatePassApiService _apiService = GuardGatePassApiService();

  final RxInt selectedTabIndex = 0.obs;

  void selectTab(int index) {
    if (index < 0 || index > 3) return;
    selectedTabIndex.value = index;
  }

  final RxString passcode = ''.obs;
  final RxBool isSearching = false.obs;
  final RxBool isMarkingEntry = false.obs;

  final Rxn<GuardGatePassModel> selectedPass = Rxn<GuardGatePassModel>();

  final RxnString searchErrorTitle = RxnString();
  final RxnString searchErrorMessage = RxnString();

  bool get isPasscodeComplete => passcode.value.length == 6;

  bool get canSearch => isPasscodeComplete && !isSearching.value;

  void addDigit(String digit) {
    if (passcode.value.length >= 6 ||
        digit.length != 1 ||
        int.tryParse(digit) == null) {
      return;
    }

    passcode.value += digit;
  }

  void removeDigit() {
    if (passcode.value.isNotEmpty) {
      passcode.value = passcode.value.substring(0, passcode.value.length - 1);
    }
  }

  void clearPasscode() {
    passcode.value = '';
  }

  void _setSearchError(String title, String message) {
    searchErrorTitle.value = title;
    searchErrorMessage.value = message;
  }

  void clearSearchError() {
    searchErrorTitle.value = null;
    searchErrorMessage.value = null;
  }

  Future<GuardGatePassModel?> searchGatePass() async {
    if (!canSearch) return null;

    isSearching.value = true;
    selectedPass.value = null;
    clearSearchError();

    try {
      final pass = await _apiService.searchGatePass(passcode.value);

      if (pass.gatePassStatus == 'expired') {
        _setSearchError(
          'Pass Expired',
          'This pass has expired. Please create a new pass.',
        );
        return null;
      }

      if (pass.gatePassStatus != 'active') {
        _setSearchError('Invalid Gate Pass', 'This Gate Pass is not active.');
        return null;
      }

      if (pass.approvalStatus != 'approved') {
        _setSearchError(
          'Approval Pending',
          pass.approvalStatus == 'pending'
              ? 'This Gate Pass is awaiting approval.'
              : 'This Gate Pass has not been approved.',
        );
        return null;
      }

      if (pass.checkedIn == true) {
        _setSearchError(
          'Entry Already Marked',
          'Entry has already been marked for this visitor.',
        );
        return null;
      }

      selectedPass.value = pass;
      return pass;
    } on ApiException catch (error) {
      _setSearchError(
        error.statusCode == 404 ? 'Pass Not Found' : 'Search Failed',
        error.statusCode == 404
            ? 'No Gate Pass found with this passcode.'
            : error.message,
      );
      return null;
    } catch (error) {
      debugPrint('Guard Gate Pass search error: $error');

      _setSearchError(
        'Something Went Wrong',
        'Unable to search Gate Pass. Please try again.',
      );
      return null;
    } finally {
      isSearching.value = false;
    }
  }

  Future<bool> markEntry() async {
    final pass = selectedPass.value;
    final passId = pass?.id;

    if (pass == null || passId == null || passId.isEmpty) {
      return false;
    }

    if (isMarkingEntry.value) return false;

    isMarkingEntry.value = true;

    try {
      final updatedPass = await _apiService.markEntry(passId);
      selectedPass.value = updatedPass;
      return true;
    } on ApiException catch (error) {
      debugPrint('Guard mark entry API error: ${error.message}');
      return false;
    } catch (error) {
      debugPrint('Guard mark entry error: $error');
      return false;
    } finally {
      isMarkingEntry.value = false;
    }
  }
}
