
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/painters/top_curve_painter.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../../common/widgets/app_button.dart';
import '../controller/login_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Background design
            Positioned.fill(
              child: CustomPaint(
                painter: TopCurvePainter(),
              ),
            ),

            // Screen content
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.05),

                  // App logo
                  Center(
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/Home.png',
                          width: 45,
                          height: 45,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          AppTexts.appName,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight * 0.01),

                  // Family illustration
                  Center(
                    child: Image.asset(
                      'assets/images/family.jpeg',
                      width: screenWidth * 0.80,
                      height: screenHeight * 0.30,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // User ID
                  _buildLabels(AppTexts.userId),
                  const SizedBox(height: 7),

                  AppTextField(
                    controller: controller.emailController,
                    height: 53,
                    hintText: AppTexts.enterUserId,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 11),

                  // Password
                  _buildLabels(AppTexts.password),
                  const SizedBox(height: 7),

                  AppTextField(
                    controller: controller.passwordController,
                    height: 53,
                    hintText: AppTexts.enterPassword,
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    isPasswordVisible: controller.isPasswordVisible,
                    onVisibilityToggle:
                        controller.togglePasswordVisibility,
                  ),

                  const SizedBox(height: 51),

                  // Login button
                  Obx(
                    () => AppButton(
                      text: controller.isLoading.value
                          ? 'Please wait...'
                          : AppTexts.login,
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.login,
                      height: 51,
                      borderRadius: 15,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Common label widget
Widget _buildLabels(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 25),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        color: AppColors.textPrimary,
      ),
    ),
  );
}
