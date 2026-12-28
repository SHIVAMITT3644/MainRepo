import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../delivery/model/delivery_model.dart';
import '../controller/guard_delivery_controller.dart';
import 'widgets/guard_delivery_details_sheet.dart';

class GuardDeliveryScreen extends StatefulWidget {
  const GuardDeliveryScreen({super.key});

  @override
  State<GuardDeliveryScreen> createState() => _GuardDeliveryScreenState();
}

class _GuardDeliveryScreenState extends State<GuardDeliveryScreen>
    with SingleTickerProviderStateMixin {
  late final GuardDeliveryController controller;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    controller = Get.put(GuardDeliveryController());
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        controller.selectTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openDeliveryDetails(DeliveryModel delivery) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) =>
          GuardDeliveryDetailsSheet(delivery: delivery, controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.softPink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'At Gate'),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value &&
                controller.deliveries.isEmpty &&
                !controller.hasLoadedOnce.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildDeliveryTab(
                  deliveries: controller.upcomingDeliveries,
                  isUpcoming: true,
                ),
                _buildDeliveryTab(
                  deliveries: controller.atGateDeliveries,
                  isUpcoming: false,
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDeliveryTab({
    required List<DeliveryModel> deliveries,
    required bool isUpcoming,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Obx(() {
            return TextField(
              controller: controller.searchController,
              onChanged: controller.updateSearch,
              decoration: InputDecoration(
                hintText: 'Search Delivery ID',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                ),
                suffixIcon: controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        onPressed: controller.clearSearch,
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            );
          }),
        ),
        Expanded(
          child: Obx(() {
            final items = isUpcoming
                ? controller.upcomingDeliveries
                : controller.atGateDeliveries;

            if (controller.isLoading.value &&
                controller.deliveries.isEmpty &&
                !controller.hasLoadedOnce.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.loadDeliveries,
              child: items.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final hasSearch =
                            controller.searchQuery.value.isNotEmpty;

                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: _emptyState(
                                icon: hasSearch
                                    ? Icons.search_off_rounded
                                    : Icons.local_shipping_outlined,
                                title: hasSearch
                                    ? 'No Deliveries Found'
                                    : isUpcoming
                                    ? 'No Upcoming Deliveries'
                                    : 'No Deliveries At Gate',
                                message: hasSearch
                                    ? 'Try searching with another Delivery ID.'
                                    : isUpcoming
                                    ? 'New upcoming deliveries will appear here.'
                                    : 'Deliveries marked At Gate will appear here.',
                              ),
                            ),
                          ],
                        );
                      },
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildDeliveryCard(
                          items[index],
                          isUpcoming: isUpcoming,
                        );
                      },
                    ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDeliveryCard(
    DeliveryModel delivery, {
    required bool isUpcoming,
  }) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _openDeliveryDetails(delivery),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppColors.softPink,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.local_shipping_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          delivery.companyName ?? 'Delivery',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${delivery.orderId ?? '-'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.hint,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(
                    Icons.apartment_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Block ${delivery.flatBlockNumber ?? '-'} · Flat ${delivery.flatNumber ?? '-'}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _statusLabel(isUpcoming),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _openDeliveryDetails(delivery),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isUpcoming
                        ? AppColors.primary
                        : const Color(0xFF2E7D32),
                    side: BorderSide(
                      color: isUpcoming
                          ? AppColors.primary
                          : const Color(0xFF2E7D32),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    isUpcoming
                        ? 'View & Mark At Gate'
                        : 'View & Mark Delivered',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusLabel(bool isUpcoming) {
    final color = isUpcoming ? AppColors.secondary : const Color(0xFF2E7D32);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isUpcoming ? 'Upcoming' : 'At Gate',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: AppColors.primary, size: 36),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
