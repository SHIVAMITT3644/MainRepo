
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/app_colors.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final bool isPassword;
  final RxBool? isPasswordVisible;
  final VoidCallback? onVisibilityToggle;
  final double? height;
  final double? iconSize;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.isPasswordVisible,
    this.onVisibilityToggle,
    this.height,
    this.iconSize,
  });

  Widget _buildTextField() {
    return SizedBox(
      height: height ?? 47,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword
            ? !(isPasswordVisible?.value ?? false)
            : false,
        style: const TextStyle(
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppColors.hint,
            fontSize: 16,
          ),

          // Prefix icon inside a pink rounded container
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11,vertical: 7),
            child: Container(
              
              height: iconSize ?? 31,
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                prefixIcon,
                color: AppColors.icon,
                size: 21,
              ),
            ),
          ),

          prefixIconConstraints: const BoxConstraints(
            minWidth: 75,
            minHeight: 70,
          ),

          // Password visibility icon
          suffixIcon: isPassword
              ? IconButton(
                  onPressed: onVisibilityToggle,
                  icon: Icon(
                    isPasswordVisible?.value == true
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: AppColors.textSecondary,
                    size: 25,
                  ),
                )
              : null,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 18,
          ),

          filled: true,
          fillColor: AppColors.white,

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE0E0E0),
              width: 1.2,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: isPassword
          ? Obx(() => _buildTextField())
          : _buildTextField(),
    );
  }
}
