import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/support_ticket_model.dart';

class SupportTicketService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<SupportTicket>> getMyTickets() async {
    final response = await _apiClient.apiGet(ApiEndpoints.mySupportTickets);

    final result = SupportTicketResponse.fromJson(
      Map<String, dynamic>.from(response),
    );

    return result.data ?? [];
  }

  Future<SupportTicket?> createTicket({
    required String flatId,
    required String title,
    required String description,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.supportTickets,
      body: {'flatId': flatId, 'title': title, 'description': description},
    );

    final responseData = Map<String, dynamic>.from(response);
    final ticketData = responseData['data'];

    if (ticketData is Map) {
      return SupportTicket.fromJson(Map<String, dynamic>.from(ticketData));
    }

    return null;
  }
}
