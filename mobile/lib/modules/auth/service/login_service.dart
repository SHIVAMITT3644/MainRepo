
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../api/api_endpoints.dart';
import '../model/login_model.dart';

class LoginService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.apiPost(
      ApiEndpoints.login,
      body: {
        'email': email,
        'password': password,
      },
    );

    return LoginResponse.fromJson(
      Map<String, dynamic>.from(response),
    );
  }
}
