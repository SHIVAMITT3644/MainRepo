import '../../../common/services/session_service.dart';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/flat_model.dart';
import '../service/flat_api_service.dart';

class FlatController extends GetxController {
  final SessionService _sessionService = Get.find<SessionService>();
  final FlatApiService _apiService = FlatApiService();

  final RxList<FlatModel> flats = <FlatModel>[].obs;
  final Rxn<FlatModel> selectedFlat = Rxn<FlatModel>();
  final RxBool isLoading = false.obs;

  Future<void>? _loadMyFlatsFuture;

  Future<void> loadMyFlats() {
    final ongoingRequest = _loadMyFlatsFuture;

    if (ongoingRequest != null) {
      return ongoingRequest;
    }

    final request = _fetchMyFlats();
    _loadMyFlatsFuture = request;

    return request.whenComplete(() {
      if (identical(_loadMyFlatsFuture, request)) {
        _loadMyFlatsFuture = null;
      }
    });
  }

  Future<void> _fetchMyFlats() async {
    if (isClosed || !_sessionService.isLoggedIn) return;

    try {
      isLoading.value = true;

      final result = await _apiService.getMyFlats();

      if (isClosed || !_sessionService.isLoggedIn) return;

      flats.assignAll(result);

      if (flats.isNotEmpty) {
        selectedFlat.value = flats.first;

        debugPrint('AUTOMATICALLY ASSIGNED FLAT ID: ${selectedFlat.value?.id}');
      } else {
        selectedFlat.value = null;

        debugPrint('NO FLATS RETURNED FOR LOGGED-IN USER');

        AppSnackbar.error(message: 'No flat is assigned to your account.');
      }
    } catch (e, stackTrace) {
      if (isClosed || !_sessionService.isLoggedIn) return;

      debugPrint('FLAT LOADING ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      AppSnackbar.error(message: e.toString());
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  String? get selectedFlatId => selectedFlat.value?.id;
}
