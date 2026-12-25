import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../profile/view/profile_screen.dart';
import '../../../common/colors/app_colors.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/widgets/app_header.dart';

import '../../announcement/view/announcements_screen.dart';
import '../../services/controller/services_controller.dart';
import '../../services/view/services_screen.dart';

import '../common/widgets/app_container_card.dart';
import '../common/widgets/dashboard_announcement_card.dart';
import '../common/widgets/dashboard_banner_carousel.dart';
import '../common/widgets/dashboard_bottom_navigation.dart';
import '../common/widgets/dashboard_quick_action.dart';

import '../controller/dashboard_user_controller.dart';

class DashboardUserScreen extends StatelessWidget {
  DashboardUserScreen({super.key});

  final DashboardUserController controller =
      Get.put(DashboardUserController());

  final ServicesController servicesController =
      Get.put(ServicesController());

  final RxInt selectedTabIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: Obx(
        () => IndexedStack(
          index: selectedTabIndex.value,
          children: [
            _buildDashboardTab(),
            AnnouncementsScreen(),
            const Center(
              child: Text('Attendance'),
            ),
            const ServicesScreen(),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add_rounded,
          size: 30,
        ),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: Obx(
        () => DashboardBottomNavigation(
          activeIndex: selectedTabIndex.value,
          onTap: (index) {
            selectedTabIndex.value = index;
          },
          onAddTap: () {},
        ),
      ),
    );
  }

  // Dashboard Tab
  Widget _buildDashboardTab() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(75),
        child: Obx(
          () => AppHeader(
            title: controller.userName,
            subtitle: controller.society.value?.name ?? 'Mera Ghar',
            onProfileTap: () {
  Get.to(() => ProfileScreen());
},
            onLogoutTap: controller.logout,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.white,
        onRefresh: controller.loadAnnouncements,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    const DashboardBannerCarousel(),
                    const SizedBox(height: 22),
                    _buildQuickActions(),
                    const SizedBox(height: 24),
                    _buildPendingApprovals(),
                    const SizedBox(height: 24),
                    _buildRecentAnnouncements(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Quick Actions Section
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppTexts.quickActions,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            DashboardQuickAction(
              title: AppTexts.gatePass,
              icon: Icons.qr_code_2_rounded,
              backgroundColor: const Color(0xFFFCEBF3),
              iconBackgroundColor: const Color(0xFFF9DCE9),
              onTap: () {},
            ),
            const SizedBox(width: 10),
            DashboardQuickAction(
              title: AppTexts.bookAmenity,
              icon: Icons.calendar_month_rounded,
              backgroundColor: const Color(0xFFFFF1E9),
              iconBackgroundColor: const Color(0xFFFFE1D5),
              onTap: () {},
            ),
            const SizedBox(width: 10),
            DashboardQuickAction(
              title: AppTexts.services,
              icon: Icons.build_rounded,
              backgroundColor: const Color(0xFFEDF7FB),
              iconBackgroundColor: const Color(0xFFDDEEF5),
             
                onTap: () {
                    Get.to(
                      () => const ServicesScreen(showBackButton: true),
                    );
                  },
              
            ),
            const SizedBox(width: 10),
            DashboardQuickAction(
              title: AppTexts.smartSupport,
              icon: Icons.support_agent_rounded,
              backgroundColor: const Color(0xFFEAF7F3),
              iconBackgroundColor: const Color(0xFFD9EEE7),
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  // Pending Approvals Section
  Widget _buildPendingApprovals() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppTexts.pendingApprovals,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 7),
        AppContainerCard(
          padding: const EdgeInsets.all(9),
          borderRadius: 11,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
          child: Row(
            children: [
              Container(
                height: 51,
                width: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8EE),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.pending_actions_rounded,
                  color: AppColors.primary,
                  size: 31,
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppTexts.noPendingApprovals,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      AppTexts.allCaughtUp,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Recent Announcements Section
  Widget _buildRecentAnnouncements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                AppTexts.recentAnnouncements,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Obx(
              () => controller.showViewAll
                  ? TextButton(
                      onPressed: () {
                        Get.to(
                          () => AnnouncementsScreen(
                            showBackButton: true,
                          ),
                        );
                      },
                      child: const Text(
                        AppTexts.viewAll,
                        style: TextStyle(
                          color: Color(0xFFE6B92E),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoadingAnnouncements.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            );
          }

          final announcement = controller.latestAnnouncement;

          if (announcement == null) {
            return AppContainerCard(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 22,
              ),
              borderRadius: 20,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
              child: Row(
                children: [
                  Container(
                    height: 65,
                    width: 65,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE8EE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: AppColors.primary,
                      size: 42,
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppTexts.noAnnouncements,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          AppTexts.allCaughtUp,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return DashboardAnnouncementCard(
            announcement: announcement,
            compact: true,
          );
        }),
      ],
    );
  }
}
