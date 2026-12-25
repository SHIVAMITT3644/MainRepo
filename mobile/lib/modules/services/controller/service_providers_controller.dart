
import 'package:get/get.dart';

import '../../flat/controller/flat_controller.dart';
import '../../../common/services/session_service.dart';
import '../../../common/utils/app_snackbar.dart';
import '../model/service_provider_model.dart';
import '../service/service_providers_api_service.dart';

class ServiceProvidersController extends GetxController {
  final ServiceProvidersApiService _apiService =
      ServiceProvidersApiService();

  final SessionService _sessionService = Get.find<SessionService>();

  FlatController get _flatController => Get.find<FlatController>();

  final RxList<ServiceProviderModel> providers =
      <ServiceProviderModel>[].obs;

  final RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;

  Future<void> loadProviders({
    required String serviceId,
  }) async {
    final societyId = _sessionService.societyId;

    if (societyId == null || societyId.isEmpty) {
      errorMessage.value = 'Society information not found.';
      AppSnackbar.error(message: errorMessage.value);
      return;
    }

    if (serviceId.isEmpty) {
      errorMessage.value = 'Service information not found.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      providers.clear();

      final result = await _apiService.getServiceProviders(
        societyId: societyId,
        serviceId: serviceId,
      );

      providers.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Unable to load service providers.';
      AppSnackbar.error(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Returns the logged-in user's review for this provider.
  // The user's assigned flat ID identifies their review.
  ProviderRatingModel? getMyReview(
    ServiceProviderModel provider,
  ) {
    final flatId = _flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      return null;
    }

    final ratings = provider.ratings ?? [];

    for (final rating in ratings) {
      if (rating.flatId == flatId) {
        return rating;
      }
    }

    return null;
  }

  Future<bool> submitRating({
    required String providerId,
    required int rating,
    String? review,
  }) async {
    final societyId = _sessionService.societyId;

    if (societyId == null || societyId.isEmpty) {
      AppSnackbar.error(
        message: 'Society information not found.',
      );
      return false;
    }

    final flatId = _flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      AppSnackbar.error(
        message: 'No flat is assigned to your account.',
      );
      return false;
    }

    try {
      final updatedProvider = await _apiService.submitRating(
        providerId: providerId,
        societyId: societyId,
        flatId: flatId,
        rating: rating,
        review: review,
      );

      final index = providers.indexWhere(
        (provider) => provider.id == providerId,
      );

      if (index != -1) {
        providers[index] = updatedProvider;
        providers.refresh();
      }

      AppSnackbar.success(
        message: 'Review submitted successfully.',
      );

      return true;
    } catch (e) {
      AppSnackbar.error(message: e.toString());
      return false;
    }
  }
}
