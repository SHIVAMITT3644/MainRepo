import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/gate_pass_model.dart';

class GatePassApiService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<GatePassModel> createGatePass({
    required String flatId,
    required String visitorType,
    required String visitorName,
    required String contactNumber,
    required String visitDate,
    required String startTime,
    required int validFor,
    required String accessLocation,
    required String visitPurpose,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.gatePasses,
      body: {
        'flatId': flatId,
        'visitorType': visitorType,
        'visitorName': visitorName,
        'contactNumber': contactNumber,
        'visitDate': visitDate,
        'startTime': startTime,
        'validFor': validFor,
        'accessLocation': accessLocation,
        'visitPurpose': visitPurpose,
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Gate Pass creation response.');
    }

    return GatePassModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  Future<List<GatePassModel>> getMyGatePasses() async {
    final response = await _apiClient.apiGet(
      ApiEndpoints.myGatePasses,
    );

    return _parseGatePassList(response, 'Gate Pass history');
  }

  Future<List<GatePassModel>> getPendingGatePassApprovals() async {
    final response = await _apiClient.apiGet(
      ApiEndpoints.pendingGatePassApprovals,
    );

    return _parseGatePassList(response, 'Pending Gate Pass approvals');
  }

  Future<GatePassModel> updateGatePassApproval({
    required String gatePassId,
    required String status,
  }) async {
    final response = await _apiClient.apiPatch(
      '${ApiEndpoints.gatePasses}/$gatePassId/approval',
      body: {
        'status': status,
      },
    );

    if (response is! Map || response['data'] is! Map) {
      throw Exception('Invalid Gate Pass approval response.');
    }

    return GatePassModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }

  List<GatePassModel> _parseGatePassList(
    dynamic response,
    String responseName,
  ) {
    if (response is! Map || response['data'] is! List) {
      throw Exception('Invalid $responseName response.');
    }

    final List<dynamic> data = response['data'];

    return data
        .map(
          (item) => GatePassModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}
