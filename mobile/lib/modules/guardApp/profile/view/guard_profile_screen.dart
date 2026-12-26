import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/services/session_service.dart';
import '../../../../common/widgets/app_header.dart';

class GuardProfileScreen extends StatelessWidget {
  const GuardProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionService>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FC),
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(75),
        child: AppHeader(
          title: 'My Profile',
          subtitle: 'Guard account details',
          isPrefixPresent: false,
          showBackButton: true,
        ),
      ),
      body: Obx(() {
        final user = session.currentUser.value;

        if (user == null) {
          return const Center(
            child: Text('Profile information is unavailable.'),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.softPink,
                    child: Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.name?.trim().isNotEmpty == true ? user.name! : 'Guard',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Employee ID: ${user.employeeId ?? '-'}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softPink,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Security Guard',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionCard(
              title: 'Personal Information',
              icon: Icons.person_outline_rounded,
              rows: [
                _ProfileRow('Full Name', user.name),
                _ProfileRow('Mobile Number', user.mobileNumber),
                _ProfileRow('Email Address', user.email),
                _ProfileRow('Address', user.address),
              ],
            ),
            const SizedBox(height: 16),
            _sectionCard(
              title: 'Employment Information',
              icon: Icons.badge_outlined,
              rows: [
                _ProfileRow('Employee ID', user.employeeId),
                _ProfileRow('Shift Time', user.shiftTime),
                _ProfileRow(
                  'Experience',
                  user.experienceYears == null
                      ? null
                      : '${user.experienceYears} years',
                ),
                _ProfileRow(
                  'Joining Date',
                  user.joinedAt == null ? null : _formatDate(user.joinedAt!),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<_ProfileRow> rows,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: AppColors.border),
          ),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      row.label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: Text(
                      row.value?.trim().isNotEmpty == true ? row.value! : '-',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _ProfileRow {
  final String label;
  final String? value;

  const _ProfileRow(this.label, this.value);
}
