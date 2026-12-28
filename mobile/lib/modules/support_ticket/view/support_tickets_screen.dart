import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/widgets/app_header.dart';
import '../../dashboard_user/common/widgets/app_container_card.dart';
import '../../dashboard_user/controller/dashboard_user_controller.dart';
import '../../profile/view/profile_screen.dart';
import '../controller/support_ticket_controller.dart';
import '../model/support_ticket_model.dart';
import 'create_support_ticket_screen.dart';

class SupportTicketsScreen extends StatelessWidget {
  SupportTicketsScreen({super.key});

  final SupportTicketController controller = Get.put(SupportTicketController());

  final DashboardUserController dashboardController =
      Get.find<DashboardUserController>();

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Widget _buildTicketCard(SupportTicket ticket) {
    final status = ticket.status ?? 'pending';
    final statusColor = _statusColor(status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppContainerCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ticket.ticketId ?? 'Ticket',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.capitalizeFirst ?? status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              ticket.title ?? '',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              ticket.description ?? '',
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(ticket.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(75),
        child: AppHeader(
          title: 'Help & Support',
          subtitle: "We're here to help you",
          isPrefixPresent: false,
          showBackButton: true,
          onProfileTap: () {
            Get.to(() => ProfileScreen());
          },
          onLogoutTap: dashboardController.logout,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Get.to(() => CreateSupportTicketScreen());

          if (result == true) {
            await controller.loadTickets();
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create Ticket'),
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadTickets,
        color: AppColors.primary,
        child: Obx(() {
          if (controller.isLoading.value && controller.tickets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.tickets.isEmpty) {
            return  Padding(
  padding: const EdgeInsets.only(
    left: 21,
    right: 21,
    top: 101,
  ),
  child: SizedBox(
    height: 201,
    width: MediaQuery.of(context).size.width,
    child: AppContainerCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.support_agent_outlined,
            size: 52,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'No support tickets yet',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Create a ticket if you need any help.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  ),
);
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: controller.tickets.length,
            itemBuilder: (context, index) {
              return _buildTicketCard(controller.tickets[index]);
            },
          );
        }),
      ),
    );
  }
}
