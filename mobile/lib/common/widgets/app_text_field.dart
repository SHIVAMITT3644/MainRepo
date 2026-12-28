import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final Widget? suffixIcon;
  final VoidCallback? onSuffixIconTap;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool enabled;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;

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
    this.suffixIcon,
    this.onSuffixIconTap,
    this.readOnly = false,
    this.onTap,
    this.enabled = true,
    this.maxLength,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
  });

  Widget _buildTextField() {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: height ?? 47,
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        enabled: enabled,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        textCapitalization: textCapitalization,
        validator: validator,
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
          counterText: '',
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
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
          suffixIcon: suffixIcon != null
              ? IconButton(
                  onPressed: onSuffixIconTap,
                  icon: suffixIcon!,
                )
              : isPassword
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
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFE0E0E0),
              width: 1.2,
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
