import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../dashboard_guard/model/guard_gate_pass_model.dart';
import '../controller/guard_gate_pass_controller.dart';
import 'widgets/guard_gate_pass_details_sheet.dart';

class GuardGatePassScreen extends StatefulWidget {
  const GuardGatePassScreen({super.key});

  @override
  State<GuardGatePassScreen> createState() => _GuardGatePassScreenState();
}

class _GuardGatePassScreenState extends State<GuardGatePassScreen>
    with SingleTickerProviderStateMixin {
  late final GuardGatePassController controller;
  late final TabController tabController;

  @override
  void initState() {
    super.initState();
    controller = Get.put(GuardGatePassController());
    tabController = TabController(length: 2, vsync: this);

    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        controller.selectTab(tabController.index);
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void openDetails(GuardGatePassModel pass) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) =>
          GuardGatePassDetailsSheet(pass: pass, controller: controller),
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
            controller: tabController,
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
              Tab(text: 'Check In'),
              Tab(text: 'All Gate Pass'),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.gatePasses.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            return TabBarView(
              controller: tabController,
              children: [
                _buildPassTab(isCheckInTab: true),
                _buildPassTab(isCheckInTab: false),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPassTab({required bool isCheckInTab}) {
    return Column(
      children: [
        if (!isCheckInTab)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Obx(
              () => TextField(
                controller: controller.searchController,
                onChanged: controller.updateSearch,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  hintText: 'Search 6-digit Passcode',
                  counterText: '',
                  prefixIcon: const Icon(Icons.search_rounded),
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
              ),
            ),
          ),
        Expanded(
          child: Obx(() {
            final items = isCheckInTab
                ? controller.checkInPasses
                : controller.allGatePasses;
            final hasSearch =
                !isCheckInTab && controller.searchQuery.value.isNotEmpty;

            final emptyState = _emptyState(
              hasSearch
                  ? 'No Gate Pass Found'
                  : isCheckInTab
                  ? 'No Visitors Checked In'
                  : 'No Gate Passes Available',
              hasSearch
                  ? 'Check the six-digit passcode and try again.'
                  : isCheckInTab
                  ? 'Visitors who check in will appear here.'
                  : 'Active and pending Gate Passes will appear here.',
              hasSearch
                  ? Icons.search_off_rounded
                  : Icons.confirmation_number_outlined,
            );

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.loadGatePasses,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (items.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: constraints.maxHeight,
                          child: emptyState,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) => _buildPassCard(
                      items[index],
                      isCheckInTab: isCheckInTab,
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPassCard(GuardGatePassModel pass, {required bool isCheckInTab}) {
    final isPending = pass.approvalStatus == 'pending';
    final statusColor = isPending
        ? const Color(0xFFB76E00)
        : isCheckInTab
        ? const Color(0xFF2E7D32)
        : AppColors.primary;

    final statusText = isPending
        ? 'Approval Pending'
        : isCheckInTab
        ? 'Checked In'
        : 'Approved';

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => openDetails(pass),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isPending ? const Color(0xFFFFFCF5) : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPending ? const Color(0xFFFFD59A) : AppColors.border,
            ),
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
                      color: isPending
                          ? const Color(0xFFFFF0D6)
                          : AppColors.softPink,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      isPending
                          ? Icons.warning_amber_rounded
                          : Icons.person_outline_rounded,
                      color: statusColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pass.visitorName ?? 'Visitor',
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
                          'Passcode: ${pass.passcode ?? '-'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            letterSpacing: 0.5,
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
                      pass.destination,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _statusLabel(statusText, statusColor),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    color: AppColors.textSecondary,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${pass.visitorType ?? 'Visitor'} · ${_formatVisitDate(pass.visitDate)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => openDetails(pass),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: statusColor,
                    side: BorderSide(color: statusColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    isPending
                        ? 'View Approval Details'
                        : isCheckInTab
                        ? 'View & Check Out'
                        : 'View & Check In',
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

  Widget _statusLabel(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _emptyState(String title, String message, IconData icon) {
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

  String _formatVisitDate(String? value) {
    if (value == null || value.isEmpty) return '-';

    final date = DateTime.tryParse(value);
    if (date == null) return value;

    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}
