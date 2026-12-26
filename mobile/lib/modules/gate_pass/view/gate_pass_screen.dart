import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/app_header.dart';
import '../controller/gate_pass_controller.dart';
import '../model/gate_pass_model.dart';
import 'gate_pass_form_screen.dart';
import 'gate_pass_details_screen.dart';

class GatePassScreen extends StatelessWidget {
  GatePassScreen({super.key});

  final GatePassController controller =
      Get.isRegistered<GatePassController>()
          ? Get.find<GatePassController>()
          : Get.put(GatePassController());

  static const Color _pink = Color(0xFFE91E63);
  static const Color _cream = Color(0xFFFFF2C9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: const AppHeader(
        title: 'Gate Pass',
        isPrefixPresent: false,
        showBackButton: true,
        color : Color(0xFFFFFDF5)
        
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFDF5),
              Color(0xFFFFF1C6),
              Color(0xFFFFEDB8),
            ],
          ),
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: _pink),
            );
          }

          return RefreshIndicator(
            color: _pink,
            onRefresh: controller.loadGatePassData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBanner(),
                  const SizedBox(height: 30),
                  _buildCategories(),
                  if (controller.gatePasses.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    _buildRecentActivity(),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFCE4E4),
            Color(0xFFFFDFC4),
          ],
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFF2C6C8),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF9B6C9),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              size: 24,
              color: _pink,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gate Pass Management',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF222222),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Create and manage visitor passes efficiently',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFF9B9290),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.visitorCategories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        final category = controller.visitorCategories[index];
        final isDelivery = category['type'] == 'delivery';

        final categoryColor = _categoryColor(index);
        final iconColor = _categoryIconColor(index);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isDelivery
                ? null
                : () {
                    controller.selectVisitorType(
                      category['type'] as String,
                    );

                    Get.to(
                      () => GatePassFormScreen(
                        visitorType: category['type'] as String,
                      ),
                    );
                  },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 51,
                    width: 51,
                    decoration: BoxDecoration(
                      color: categoryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      category['icon'] as IconData,
                      size: 26,
                      color: isDelivery ? Colors.grey : iconColor,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    category['title'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF252525),
                    ),
                  ),
                  if (isDelivery) ...[
                    const SizedBox(height: 3),
                    const Text(
                      'Coming soon',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _categoryColor(int index) {
    const colors = [
      Color(0xFFDCEEDB),
      Color(0xFFFFEBC3),
      Color(0xFFDDF0C9),
      Color(0xFFF2D4E8),
      Color(0xFFFFDCC8),
    ];
    return colors[index % colors.length];
  }

  Color _categoryIconColor(int index) {
    const colors = [
      Color(0xFF2196E8),
      Color(0xFFF3A000),
      Color(0xFF42A85A),
      Color(0xFF9C27B0),
      Color(0xFFE64B45),
    ];
    return colors[index % colors.length];
  }

  Widget _buildRecentActivity() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                color: _pink,
                size: 21,
              ),
              const SizedBox(width: 11),
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF252525),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          ...controller.gatePasses.take(3).map(_buildRecentPass),
        ],
      ),
    );
  }

  Widget _buildRecentPass(GatePassModel pass) {
    final isApproved = pass.approvalStatus == 'approved';
    final isExpired = pass.gatePassStatus == 'expired';

    final statusColor = isExpired
        ? const Color(0xFFD9534F)
        : isApproved
            ? const Color(0xFF63A878)
            : const Color(0xFFE39A35);

    final statusBackground = isExpired
        ? const Color(0xFFFCE8E7)
        : isApproved
            ? const Color(0xFFE4F2E5)
            : const Color(0xFFFFF0D9);

    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () {
        Get.to(
          () => GatePassDetailsScreen(
            pass: pass,
            flats: controller.flats.toList(),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFFCE8EF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Color(0xFFD52B70),
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pass.visitorName ?? 'Visitor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(0xFF252525),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    pass.accessLocation == 'lobby'
                        ? 'Allowed in lobby'
                        : 'Allowed in flat',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF929292),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: statusBackground,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                isExpired
                    ? 'EXPIRED'
                    : isApproved
                        ? 'ACTIVE'
                        : 'PENDING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
