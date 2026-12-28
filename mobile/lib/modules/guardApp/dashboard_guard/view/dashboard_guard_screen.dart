import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/services/session_service.dart';
import '../../../../common/widgets/app_header.dart';
import '../../../../routes/app_routes.dart';
import '../../daily_pass/view/guard_daily_pass_screen.dart';
import '../../gate_pass/view/guard_gate_pass_screen.dart';
import '../../gate_pass/view/guard_create_gate_pass_screen.dart';
import '../../delivery/view/guard_delivery_screen.dart';
import '../../delivery/view/guard_create_delivery_screen.dart';
import '../../phone_directory/view/guard_phone_directory_screen.dart';
import '../../vehicle_directory/view/guard_vehicle_directory_screen.dart';
import '../../profile/view/guard_profile_screen.dart';
import '../controller/guard_dashboard_controller.dart';
import 'widgets/guard_bottom_navigation.dart';
import 'widgets/guard_home_tab.dart';
import 'widgets/guard_pass_details_sheet.dart';
import 'widgets/guard_message_dialog.dart';
import 'widgets/guard_drawer.dart';

class DashboardGuardScreen extends StatelessWidget {
  const DashboardGuardScreen({super.key});

  Future<void> _logout() async {
    await Get.find<SessionService>().clearSession();
    Get.offAllNamed(AppRoutes.login);
  }

  void _openDrawerPage(
    BuildContext drawerContext,
    GuardDashboardController controller,
    Widget page,
  ) {
    Navigator.of(drawerContext).pop();
    controller.selectTab(0);
    Future<void>.delayed(Duration.zero, () => Get.to(() => page));
  }

  Future<void> _searchPass(GuardDashboardController controller) async {
    final pass = await controller.searchGatePass();

    if (pass == null) {
      final title = controller.searchErrorTitle.value;
      final message = controller.searchErrorMessage.value;

      if (title != null && message != null) {
        await Get.dialog(
          GuardMessageDialog(
            title: title,
            message: message,
            isExpired: title == 'Pass Expired',
          ),
          barrierDismissible: false,
        );

        controller.clearSearchError();
      }

      return;
    }

    if (Get.context == null) return;

    await showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => GuardPassDetailsSheet(pass: pass, controller: controller),
    );
  }

  Widget _buildTab(int index, GuardDashboardController controller) {
    switch (index) {
      case 0:
        return GuardHomeTab(
          controller: controller,
          onSearch: () => _searchPass(controller),
        );

      case 1:
        return const GuardGatePassScreen();

      case 2:
        return const GuardDailyPassScreen();

      case 3:
        return const GuardDeliveryScreen();

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GuardDashboardController());

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFFFF9FC),
      drawer: GuardDrawer(
        onHomeTap: () {
          Navigator.of(context).pop();
          controller.selectTab(0);
        },
        onPhoneDirectoryTap: () {
          _openDrawerPage(
            context,
            controller,
            const GuardPhoneDirectoryScreen(),
          );
        },
        onVehicleTap: () {
          _openDrawerPage(
            context,
            controller,
            const GuardVehicleDirectoryScreen(),
          );
        },
        onProfileTap: () {
          _openDrawerPage(context, controller, const GuardProfileScreen());
        },
        onLogoutTap: () {
          Navigator.of(context).pop();
          _logout();
        },
      ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(75),
        child: Builder(
          builder: (headerContext) => Stack(
            children: [
              Obx(
                () => AppHeader(
                  title: _titleForTab(controller.selectedTabIndex.value),
                  subtitle: _subtitleForTab(controller.selectedTabIndex.value),
                  isPrefixPresent: false,
                  showMenuButton: true,
                  onProfileTap: () {
                    Scaffold.of(headerContext).openDrawer();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Obx(
          () => _buildTab(controller.selectedTabIndex.value, controller),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.bottomSheet(
            Container(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Create New',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      leading: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: AppColors.primary,
                      ),
                      title: const Text('Create Gate Pass'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        Get.back();
                        Get.to(() => const GuardCreateGatePassScreen());
                      },
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      leading: const Icon(
                        Icons.local_shipping_rounded,
                        color: AppColors.primary,
                      ),
                      title: const Text('Create Delivery Pass'),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        Get.back();
                        Get.to(() => const GuardCreateDeliveryScreen());
                      },
                    ),
                  ),
                ],
              ),
            ),
            isScrollControlled: true,
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Obx(
        () => GuardBottomNavigation(
          activeIndex: controller.selectedTabIndex.value,
          onTap: controller.selectTab,
          onAddTap: () {},
        ),
      ),
    );
  }

  String _subtitleForTab(int index) {
    switch (index) {
      case 0:
        return 'verify gate passes before entry';
      case 1:
        return 'manage Gatepasses';
      case 2:
        return 'mark attendance of staff';
      case 3:
        return 'receive and manage deliveries';
      default:
        return 'Guard dashboard';
    }
  }
    String _titleForTab(int index) {
    switch (index) {
      case 0:
        return 'Gate_Pass_Verification';
      case 1:
        return 'Gate_Pass_Management';
      case 2:
        return 'Daily_Pass_Management';
      case 3:
        return 'Delivery_Management';
      default:
        return 'Guard dashboard';
    }
  }
}
