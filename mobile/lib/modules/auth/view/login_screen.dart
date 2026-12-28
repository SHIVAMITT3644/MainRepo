import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/painters/top_curve_painter.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../../common/widgets/app_button.dart';
import '../controller/login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<LoginController>();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: TopCurvePainter())),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.05),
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
                  Center(
                    child: Image.asset(
                      'assets/images/family.jpeg',
                      width: screenWidth * 0.80,
                      height: screenHeight * 0.30,
                      fit: BoxFit.contain,
                    ),
                  ),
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
                  _buildLabels(AppTexts.password),
                  const SizedBox(height: 7),
                  AppTextField(
                    controller: controller.passwordController,
                    height: 53,
                    hintText: AppTexts.enterPassword,
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    isPasswordVisible: controller.isPasswordVisible,
                    onVisibilityToggle: controller.togglePasswordVisibility,
                  ),
                  const SizedBox(height: 51),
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

Widget _buildLabels(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 25),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, color: AppColors.textPrimary),
    ),
  );
}
