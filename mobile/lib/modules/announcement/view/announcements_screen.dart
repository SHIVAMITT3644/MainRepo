import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../profile/view/profile_screen.dart';
import '../../../common/colors/app_colors.dart';
import '../../../common/widgets/app_header.dart';
import '../../dashboard_user/common/widgets/app_container_card.dart';
import '../../dashboard_user/common/widgets/dashboard_announcement_card.dart';
import '../../dashboard_user/controller/dashboard_user_controller.dart';

class AnnouncementsScreen extends StatelessWidget {
   final bool showBackButton;
  AnnouncementsScreen({super.key,this.showBackButton = false,});

  final DashboardUserController controller =
      Get.find<DashboardUserController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: PreferredSize(
  preferredSize: const Size.fromHeight(75),
  child: AppHeader(
  title: 'Announcements',
  subtitle: controller.society.value?.name ?? 'Mera Ghar',
  isPrefixPresent: false,
  showBackButton: showBackButton,
  onProfileTap: () {
  Get.to(() => ProfileScreen());
},
  onLogoutTap: controller.logout,
),
),

      body: RefreshIndicator(
        onRefresh: controller.loadAnnouncements,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: Obx(() {
                if (controller.isLoadingAnnouncements.value &&
                    controller.announcements.isEmpty) {
                  return const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (controller.announcements.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppContainerCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.campaign_outlined,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No announcements available',
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final announcement =
                          controller.announcements[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: DashboardAnnouncementCard(
                          announcement: announcement,
                        ),
                      );
                    },
                    childCount: controller.announcements.length,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
