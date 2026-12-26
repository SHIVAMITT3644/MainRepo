import 'package:get/get.dart';

import '../../../common/utils/app_snackbar.dart';
import '../model/support_ticket_model.dart';
import '../service/support_ticket_service.dart';

class SupportTicketController extends GetxController {
  final SupportTicketService _service = SupportTicketService();

  final RxList<SupportTicket> tickets = <SupportTicket>[].obs;

  final isLoading = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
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

      await _service.createTicket(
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
