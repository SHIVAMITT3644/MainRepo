import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/flat_model.dart';
import '../service/flat_api_service.dart';

class FlatController extends GetxController {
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
    try {
      isLoading.value = true;

      final result = await _apiService.getMyFlats();

      flats.assignAll(result);

      if (flats.isNotEmpty) {
        selectedFlat.value = flats.first;

        debugPrint(
          'AUTOMATICALLY ASSIGNED FLAT ID: ${selectedFlat.value?.id}',
        );
      } else {
        selectedFlat.value = null;

        debugPrint('NO FLATS RETURNED FOR LOGGED-IN USER');

        AppSnackbar.error(
          message: 'No flat is assigned to your account.',
        );
      }
    } catch (e, stackTrace) {
      debugPrint('FLAT LOADING ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      AppSnackbar.error(
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

  String? get selectedFlatId => selectedFlat.value?.id;
}
