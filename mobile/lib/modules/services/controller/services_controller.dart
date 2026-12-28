
import 'package:get/get.dart';

import '../../../common/services/session_service.dart';
import '../../../common/utils/app_snackbar.dart';
import '../model/service_model.dart';
import '../service/services_api_service.dart';

class ServicesController extends GetxController {
  final ServicesApiService _servicesApiService = ServicesApiService();
  final SessionService _sessionService = Get.find<SessionService>();

  final RxList<ServiceModel> services = <ServiceModel>[].obs;
  final RxBool isLoading = false.obs;

  // Search query is stored in the controller so it survives navigation.
  final RxString searchQuery = ''.obs;

  Future<void> loadServices() async {
    final societyId = _sessionService.societyId;

    if (societyId == null || societyId.isEmpty) {
      AppSnackbar.error(message: 'Society information not found.');
      return;
    }

    try {
      isLoading.value = true;

      final result = await _servicesApiService.getServices(societyId);

      services.assignAll(result);
    } catch (e) {
      AppSnackbar.error(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  List<ServiceModel> get filteredServices {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) {
      return services.toList();
    }

    return services.where((service) {
      final name = service.name?.toLowerCase() ?? '';
      final description = service.description?.toLowerCase() ?? '';

      return name.contains(query) || description.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadServices();
  }
}
