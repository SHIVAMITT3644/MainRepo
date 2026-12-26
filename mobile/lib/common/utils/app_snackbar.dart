
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppSnackbar {
  AppSnackbar._();

  // Success Snackbar
  static void success({
    required String message,
    String? title,
  }) {
    Get.snackbar(
      title ?? 'Success',
      message,
      backgroundColor: const Color(0xFF2E7D32),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
    );
  }

  // Error Snackbar
  static void error({
    required String message,
    String? title,
  }) {
    Get.snackbar(
      title ?? 'Error',
      message,
      backgroundColor: const Color(0xFFC62828),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
    );
  }
}
