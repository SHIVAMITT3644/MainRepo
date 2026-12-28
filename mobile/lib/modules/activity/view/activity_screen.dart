import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../common/widgets/app_header.dart';
import '../../../common/colors/app_colors.dart';
import '../../profile/view/profile_screen.dart';
import '../../gate_pass/controller/gate_pass_controller.dart';
import '../../gate_pass/model/gate_pass_model.dart';
import '../../gate_pass/view/gate_pass_details_screen.dart';
import '../../dashboard_user/controller/dashboard_user_controller.dart';
import '../../delivery/controller/delivery_controller.dart';
import '../../delivery/model/delivery_model.dart';
import '../../delivery/view/delivery_details_screen.dart';
import '../../daily_pass/view/daily_pass_content.dart';
import '../../daily_pass/controller/daily_pass_controller.dart';


class ActivityScreen extends StatelessWidget {
  ActivityScreen({super.key});

  final GatePassController controller =
      Get.isRegistered<GatePassController>()
          ? Get.find<GatePassController>()
          : Get.put(GatePassController());

  final DashboardUserController dashboardController = Get.find<DashboardUserController>();

  final DeliveryController deliveryController =
      Get.isRegistered<DeliveryController>()
          ? Get.find<DeliveryController>()
          : Get.put(DeliveryController());

  final RxInt selectedCategory = 0.obs;

  static const List<String> categories = [
    'Gatepass',
    'Delivery',
    'Dailypass',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar : PreferredSize(
            preferredSize: const Size.fromHeight(75),
            child: AppHeader(
            title: 'Activity',
            subtitle: 'Track your gate pass, delivery, and daily pass activities',
            isPrefixPresent: false,
            onProfileTap: () {
              Get.to(() => ProfileScreen());
            },
            onLogoutTap: dashboardController.logout,
          ),
        ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  if (selectedCategory.value == 1) {
                    await deliveryController.getMyDeliveries();
                  } else if (selectedCategory.value == 0) {
                    await controller.loadGatePassLists();
                  } else if (selectedCategory.value == 2 &&
                      Get.isRegistered<DailyPassController>()) {
                    await Get.find<DailyPassController>().loadStaff();
                  }
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildCategorySelector(),
                          const SizedBox(height: 16),
                          Obx(() {
                            if (selectedCategory.value == 1) {
                              return _buildDeliveryContent();
                            }

                            if (selectedCategory.value == 2) {
                              return DailyPassContent();
                            }

                            return Column(
                              children: [
                                _buildGatePassSelector(),
                                const SizedBox(height: 22),
                                _buildGatePassContent(),
                              ],
                            );
                          }),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    const icons = [
      Icons.qr_code_2_rounded,
      Icons.local_shipping_rounded,
      Icons.badge_outlined,
    ];

    const iconColors = [
      Color(0xFFE58C95),
      Color(0xFFE58C35),
      Color(0xFF8055B7),
    ];

    const iconBackgrounds = [
      Color(0xFFCCEA99),
      Color(0xFFFFEBD9),
      Color(0xFFEDE2F8),
    ];

    return Obx(
      () => Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F5),
          borderRadius: BorderRadius.circular(21),
        ),
        child: Row(
          children: List.generate(categories.length, (index) {
            final isSelected = selectedCategory.value == index;

            return Expanded(
              child: GestureDetector(
                onTap: () => selectedCategory.value = index,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 37,
                        width: 37,
                        decoration: BoxDecoration(
                          color: iconBackgrounds[index],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icons[index],
                          color: iconColors[index],
                          size: 21,
                        ),
                      ),
                      Text(
                        categories[index],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildGatePassSelector() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F5),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            _buildGatePassTab('Pending Approval', 0),
            _buildGatePassTab('My Gatepass', 1),
          ],
        ),
      ),
    );
  }

  Widget _buildGatePassTab(String title, int index) {
    final isSelected = controller.selectedGatePassTab.value == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedGatePassTab.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppColors.white
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGatePassContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.only(top: 100),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ),
        );
      }

      final passes = controller.selectedGatePassTab.value == 0
          ? controller.pendingGatePasses.toList()
          : controller.gatePasses.toList();

      if (passes.isEmpty) {
        return _buildEmptyState();
      }

      return Column(
        children: passes.map((pass) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: controller.selectedGatePassTab.value == 0
                ? _buildPendingCard(pass)
                : _buildMyGatePassCard(pass),
          );
        }).toList(),
      );
    });
  }

  Widget _buildPendingCard(GatePassModel pass) {
  final passId = pass.id;

  return Obx(() {
    final isUpdating = passId != null &&
        controller.updatingApprovalIds.contains(passId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAEAEA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _visitorIcon(),
              const SizedBox(width: 7),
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
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(
                'ACTIVE',
                const Color(0xFFE5F4E8),
                const Color(0xFF55A56A),
              ),
            ],
          ),
          const SizedBox(height: 11),
          _reasonRow(pass.visitPurpose),
          const SizedBox(height: 15),

          if (isUpdating)
            const Column(
              children: [
                LinearProgressIndicator(
                  minHeight: 4,
                  color: AppColors.primary,
                  backgroundColor: Color(0xFFFFE4EF),
                ),
                SizedBox(height: 8),
                Text(
                  'Processing your request...',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _approvalButton(
                    title: 'APPROVE',
                    icon: Icons.check_circle,
                    color: const Color(0xFF4CAF50),
                    isLoading: false,
                    onTap: () => controller.updateApproval(
                      pass: pass,
                      status: 'approved',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _approvalButton(
                    title: 'REJECT',
                    icon: Icons.cancel,
                    color: const Color(0xFFEF4444),
                    isLoading: false,
                    onTap: () => controller.updateApproval(
                      pass: pass,
                      status: 'rejected',
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  });
}

  Widget _buildMyGatePassCard(GatePassModel pass) {
    final isExpired = pass.gatePassStatus == 'expired';
    final isRejected = pass.approvalStatus == 'rejected';
    final isApproved = pass.approvalStatus == 'approved';

    return GestureDetector(
      onTap: () {
        Get.to(
            () => GatePassDetailsScreen(
              pass: pass,
              flats: controller.flats.toList(),
            ),
            preventDuplicates: false,
          );
      },
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFEAEAEA)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _visitorIcon(),
            const SizedBox(width: 16),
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
                  const SizedBox(height: 2),
                  Text(
                    'Pass ${pass.passcode ?? '-'}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _reasonRow(pass.visitPurpose),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      _statusChip(
                        isExpired ? 'EXPIRED' : 'ACTIVE',
                        isExpired
                            ? const Color(0xFFFFF4DF)
                            : const Color(0xFFE5F4E8),
                        isExpired
                            ? const Color(0xFFE5A52E)
                            : const Color(0xFF55A56A),
                      ),
                      _statusChip(
                        isRejected
                            ? 'REJECTED'
                            : isApproved
                                ? 'APPROVED'
                                : 'PENDING',
                        isRejected
                            ? const Color(0xFFFFE7E7)
                            : isApproved
                                ? const Color(0xFFE5F4E8)
                                : const Color(0xFFFFF4DF),
                        isRejected
                            ? const Color(0xFFE34D4D)
                            : isApproved
                                ? const Color(0xFF55A56A)
                                : const Color(0xFFE5A52E),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 29,
            ),
          ],
        ),
      ),
    );
  }

  Widget _visitorIcon() {
    return Container(
      height: 44,
      width: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFFFEDF3),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.person_outline_rounded,
        color: AppColors.primary,
        size: 27,
      ),
    );
  }

  Widget _reasonRow(String? reason) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 20,
          color: Color(0xFF7777B9),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
              children: [
                const TextSpan(text: 'Reason: '),
                TextSpan(
                  text: reason?.isNotEmpty == true ? reason! : '-',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusChip(String title, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: foreground,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _approvalButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback? onTap,
  }) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.65),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 5),
        ),
        child: isLoading
            ? const SizedBox(
                height: 21,
                width: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 7),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isPending = controller.selectedGatePassTab.value == 0;

    return SizedBox(
      width: double.infinity,
      height: 350,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isPending
                ? Icons.qr_code_scanner_rounded
                : Icons.history_rounded,
            size: 51,
            color: AppColors.primary,
          ),
          const SizedBox(height: 11),
          Text(
            isPending
                ? 'No pending approvals.'
                : 'No Gate Passes found.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildDeliveryContent() {
    return Obx(() {
      if (deliveryController.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.only(top: 100),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ),
        );
      }

      final deliveries = deliveryController.deliveries.toList();

      if (deliveries.isEmpty) {
        return const SizedBox(
          width: double.infinity,
          height: 350,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 52,
                  color: AppColors.primary,
                ),
                SizedBox(height: 12),
                Text(
                  'No deliveries found.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        children: deliveries.map(_buildDeliveryCard).toList(),
      );
    });
  }

  Widget _buildDeliveryCard(DeliveryModel delivery) {
    final status = (delivery.deliveryStatus ?? 'upcoming').toUpperCase();

    return GestureDetector(
      onTap: () {
        Get.to(
          () => DeliveryDetailsScreen(delivery: delivery),
          preventDuplicates: false,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFEAEAEA)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFE5F4FC),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                size: 35,
                color: Color(0xFF2196D2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    delivery.companyName ?? 'Delivery',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Order ID: ${delivery.orderId?.isNotEmpty == true ? delivery.orderId : '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5FC),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF238CC4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
