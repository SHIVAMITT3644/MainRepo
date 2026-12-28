import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../controller/guard_dashboard_controller.dart';
import 'guard_number_pad.dart';
import 'guard_passcode_input.dart';

class GuardHomeTab extends StatelessWidget {
  final GuardDashboardController controller;
  final VoidCallback onSearch;

  const GuardHomeTab({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.verified_user_rounded,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Verify Gate Pass',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Enter the 6-digit passcode provided by the visitor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 34),
            GuardPasscodeInput(passcode: controller.passcode.value),
            const SizedBox(height: 34),
            GuardNumberPad(
              onDigit: controller.addDigit,
              onDelete: controller.removeDigit,
              onClear: controller.clearPasscode,
              enabled: !controller.isSearching.value,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: controller.canSearch ? 1 : 0.45,
                child: ElevatedButton(
                  onPressed: controller.canSearch ? onSearch : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: controller.isSearching.value
                      ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(
                          'Search Gate Pass',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
