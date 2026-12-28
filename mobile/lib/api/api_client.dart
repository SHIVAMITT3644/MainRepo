
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../common/services/session_service.dart';
import 'api_endpoints.dart';

// Central API Exception
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiClient extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = ApiEndpoints.baseUrl;
    httpClient.timeout = const Duration(seconds: 30);

    // Automatically attach access token to every request
    httpClient.addRequestModifier<dynamic>((request) {
      final sessionService = Get.find<SessionService>();
      final token = sessionService.accessToken.value;

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      return request;
    });

    super.onInit();
  }

  // GET
  Future<dynamic> apiGet(
    String endpoint, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) {
    return _execute(
      () => get(
        endpoint,
        query: query,
        headers: headers,
      ),
    );
  }

  // POST
  Future<dynamic> apiPost(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return _execute(
      () => post(
        endpoint,
        body,
        headers: headers,
      ),
    );
  }

  // PUT
  Future<dynamic> apiPut(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return _execute(
      () => put(
        endpoint,
        body,
        headers: headers,
      ),
    );
  }

  // PATCH
  Future<dynamic> apiPatch(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    return _execute(
      () => patch(
        endpoint,
        body,
        headers: headers,
      ),
    );
  }

  // DELETE
  Future<dynamic> apiDelete(
    String endpoint, {
    Map<String, String>? headers,
  }) {
    return _execute(
      () => delete(
        endpoint,
        headers: headers,
      ),
    );
  }

  // Central execution
  Future<dynamic> _execute(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        message: 'Request timed out. Please try again.',
      );
    } on SocketException {
      throw ApiException(
        message: 'No internet connection. Please check your network.',
      );
    } catch (e, stackTrace) {
      debugPrint('API CLIENT UNEXPECTED ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      throw ApiException(
        message: 'Something went wrong. Please try again.',
      );
    }
  }

  // Central response handling
  dynamic _handleResponse(Response<dynamic> response) {
    final statusCode = response.statusCode;
    final responseBody = response.body;

    if (statusCode != null &&
        statusCode >= 200 &&
        statusCode < 300) {
      return responseBody;
    }

    String message = 'Something went wrong. Please try again.';

    if (responseBody is Map) {
      message = responseBody['message']?.toString() ??
          responseBody['error']?.toString() ??
          message;
    }

    throw ApiException(
      message: message,
      statusCode: statusCode,
    );
  }
}
