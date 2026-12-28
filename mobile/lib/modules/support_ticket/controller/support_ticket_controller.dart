import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../../flat/controller/flat_controller.dart';
import '../model/support_ticket_model.dart';
import '../service/support_ticket_service.dart';

class SupportTicketController extends GetxController {
  final SupportTicketService _service = SupportTicketService();

  late final FlatController _flatController;

  final RxList<SupportTicket> tickets = <SupportTicket>[].obs;

  final isLoading = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();

    _flatController = Get.isRegistered<FlatController>()
        ? Get.find<FlatController>()
        : Get.put(FlatController());

    loadTickets();
  }

  Future<void> loadTickets() async {
    try {
      isLoading.value = true;
      final result = await _service.getMyTickets();
      tickets.assignAll(result);
    } catch (e) {
      AppSnackbar.error(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createTicket({
    required String title,
    required String description,
  }) async {
    if (isSubmitting.value) return false;

    try {
      isSubmitting.value = true;

      if (_flatController.selectedFlatId == null) {
        await _flatController.loadMyFlats();
      }

      final flatId = _flatController.selectedFlatId;

      if (flatId == null) {
        AppSnackbar.error(
          message: 'No selected flat found. Please try again.',
        );
        return false;
      }

      await _service.createTicket(
        flatId: flatId,
        title: title.trim(),
        description: description.trim(),
      );

      await loadTickets();
      return true;
    } catch (e) {
      AppSnackbar.error(message: e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
