import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/flat_model.dart';

class FlatApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<FlatModel>> getAllFlats() async {
    return getMyFlats();
  }

  Future<List<FlatModel>> getMyFlats() async {
    final response = await _apiClient.apiGet(ApiEndpoints.flats);

    debugPrint('========== MY FLATS RESPONSE ==========');
    debugPrint('$response');

    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid flats API response.');
    }

    final List<dynamic> data = response['data'];

    final flats = data
        .map((item) => FlatModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    debugPrint('TOTAL FLATS: ${flats.length}');

    for (final flat in flats) {
      debugPrint(
        'Flat ID: ${flat.id}, '
        'Owner ID: ${flat.ownerId}, '
        'Society ID: ${flat.societyId}',
      );
    }

    return flats;
  }
}
