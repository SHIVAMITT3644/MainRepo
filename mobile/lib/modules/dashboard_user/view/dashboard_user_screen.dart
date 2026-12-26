import '../../gate_pass/view/gate_pass_screen.dart';
import '../../activity/view/activity_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../delivery/view/delivery_form_screen.dart';
import '../../support_ticket/view/create_support_ticket_screen.dart';
import '../../support_ticket/controller/support_ticket_controller.dart';
import '../common/widgets/create_new_bottom_sheet.dart';
import '../../profile/view/profile_screen.dart';
import '../../../common/colors/app_colors.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/widgets/app_header.dart';
import '../../support_ticket/view/support_tickets_screen.dart';
import '../../announcement/view/announcements_screen.dart';
import '../../services/controller/services_controller.dart';
import '../../services/view/services_screen.dart';
import '../../gate_pass/controller/gate_pass_controller.dart';
import '../../gate_pass/model/gate_pass_model.dart';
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

  final GatePassController gatePassController =
    Get.isRegistered<GatePassController>()
        ? Get.find<GatePassController>()
        : Get.put(GatePassController());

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
            ActivityScreen(),
            const ServicesScreen(),
          ],
        ),
      ),

      
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        CreateNewBottomSheet.show(
          context: context,
          onGatePassTap: () {
            Get.to(() => GatePassScreen());
          },
          onDeliveryTap: () {
            Get.to(() => const DeliveryFormScreen());
          },
          onRequestTicketTap: () {
            if (!Get.isRegistered<SupportTicketController>()) {
              Get.put(SupportTicketController());
            }

            Get.to(() => const CreateSupportTicketScreen());
          },
        );
      },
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
              onTap: () { Get.to(() => GatePassScreen()); },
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
              onTap: () {
    Get.to(() => SupportTicketsScreen());
  },
            ),
          ],
        ),
      ],
    );
  }

  // Pending Approvals Section
 // Pending Approvals Section
Widget _buildPendingApprovals() {

      return Obx(() 
      {
        final pendingPasses = gatePassController.pendingGatePasses.toList();
        final visiblePasses = pendingPasses.take(2).toList();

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
            const SizedBox(height: 12),

            if (pendingPasses.isEmpty)
              AppContainerCard(
                padding: const EdgeInsets.all(9),
                borderRadius: 11,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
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
              )
            else ...[
              ...visiblePasses.map(
                (pass) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildDashboardPendingApprovalCard(pass),
                ),
              ),

              if (pendingPasses.length > 2)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      gatePassController.selectedGatePassTab.value = 0;
                      selectedTabIndex.value = 2;
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      });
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
Widget _buildDashboardPendingApprovalCard(GatePassModel pass) {
  final passId = pass.id;

  return Obx(() {
    final isUpdating = passId != null &&
        gatePassController.updatingApprovalIds.contains(passId);

    return AppContainerCard(
      padding: const EdgeInsets.all(13),
      borderRadius: 15,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 7,
          offset: const Offset(0, 3),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEDF3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pass.visitorName ?? 'Visitor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Pass ${pass.passcode ?? '-'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PENDING',
                  style: TextStyle(
                    color: Color(0xFFE5A52E),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Reason: ${pass.visitPurpose?.isNotEmpty == true ? pass.visitPurpose : '-'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isUpdating
                      ? null
                      : () => gatePassController.updateApproval(
                            pass: pass,
                            status: 'approved',
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor:
                        const Color(0xFF4CAF50).withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text('APPROVE'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: isUpdating
                      ? null
                      : () => gatePassController.updateApproval(
                            pass: pass,
                            status: 'rejected',
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor:
                        const Color(0xFFEF4444).withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text('REJECT'),
                ),
              ),
            ],
          ),
          if (isUpdating)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  });
}

}
