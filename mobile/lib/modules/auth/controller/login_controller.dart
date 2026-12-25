
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/api_client.dart';
import '../../../common/services/session_service.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../model/login_model.dart';
import '../service/login_service.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isPasswordVisible = false.obs;
  final isLoading = false.obs;

  final LoginService _loginService = LoginService();
  final SessionService _sessionService = Get.find<SessionService>();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Validate Gmail address
  bool _isValidGmail(String email) {
    final gmailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
    );

    return gmailRegex.hasMatch(email);
  }

  // Login validation

  bool _validateLogin() {
    final email = emailController.text.trim();
    final password = passwordController.text;

    final List<String> errors = [];

    // Empty field validation
    if (email.isEmpty && password.isEmpty) {
      errors.add(AppTexts.emailAndPasswordCannotBeEmpty);
    } else {
      if (email.isEmpty) {
        errors.add(AppTexts.emailCannotBeEmpty);
      }

      if (password.isEmpty) {
        errors.add(AppTexts.passwordCannotBeEmpty);
      }
    }

    // Validate Gmail only when email is entered
    if (email.isNotEmpty && !_isValidGmail(email)) {
      errors.add(AppTexts.invalidEmail);
    }

    // Validate password only when password is entered
    if (password.isNotEmpty && password.length <= 6) {
      errors.add(AppTexts.shortPassword);
    }

    if (errors.isNotEmpty) {
      AppSnackbar.error(
        title: AppTexts.validation,
        message: errors.join('\n'),
      );

      return false;
    }

    return true;
  }


  Future<void> login() async {
    if (!_validateLogin()) return;

    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final LoginResponse response = await _loginService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final LoginData? loginData = response.data;
      final String? role = loginData?.user?.role;

      if (response.success != true ||
          loginData?.user == null ||
          loginData?.accessToken == null ||
          loginData!.accessToken!.isEmpty) {
        throw ApiException(
          message: response.message ?? AppTexts.loginFailedMessage,
        );
      }

      // Save user and token
      await _sessionService.saveSession(loginData);

      // Role-based navigation
      switch (role) {
        case 'admin':
        case 'flatOwner':
          Get.offAllNamed(AppRoutes.dashboardUser);
          break;

        case 'guard':
          Get.offAllNamed(AppRoutes.dashboardGuard);
          break;

        default:
          _sessionService.clearSession();

          AppSnackbar.error(
            title: AppTexts.error,
            message: AppTexts.unsupportedRole,
          );
          return;
      }

      AppSnackbar.success(
        title: AppTexts.success,
        message: response.message ?? AppTexts.loginSuccessful,
      );
    } on ApiException catch (e) {
      AppSnackbar.error(
        title: AppTexts.loginFailed,
        message: e.message,
      );
    } catch (e) {
      AppSnackbar.error(
        title: AppTexts.error,
        message: AppTexts.somethingWentWrong,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
