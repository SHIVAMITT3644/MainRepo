import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/announcement_model.dart';

class AnnouncementService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<Announcement>> getAnnouncements({
    required String societyId,
  }) async {
    final response = await _apiClient.apiGet(
      ApiEndpoints.announcements,
      query: {
        'societyId': societyId,
      },
    );

    final announcementResponse = AnnouncementResponse.fromJson(
      Map<String, dynamic>.from(response),
    );

    return announcementResponse.data ?? [];
  }
}
