import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../../dashboard_guard/model/guard_gate_pass_model.dart';
import '../../controller/guard_gate_pass_controller.dart';

class GuardGatePassDetailsSheet extends StatelessWidget {
  final GuardGatePassModel pass;
  final GuardGatePassController controller;

  const GuardGatePassDetailsSheet({
    super.key,
    required this.pass,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = pass.approvalStatus == 'pending';
    final isCheckedIn = pass.checkedIn == true;
    final isCheckOut = isCheckedIn && pass.gatePassStatus == 'active';
    final hasAction =
        !isPending &&
        pass.approvalStatus == 'approved' &&
        (isCheckOut || (!isCheckedIn && pass.gatePassStatus == 'active'));

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            12,
            22,
            22 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    decoration: BoxDecoration(
                      color: AppColors.softPink,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.confirmation_number_rounded,
                      color: AppColors.primary,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pass.visitorName ?? 'Visitor',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gate Pass: ${pass.gatePassId ?? '-'}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (isPending) ...[
                _approvalWarning(),
                const SizedBox(height: 22),
              ],
              const Text(
                'Visitor Details',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _detailRow(
                Icons.person_outline_rounded,
                'Visitor Name',
                pass.visitorName ?? '-',
              ),
              _detailRow(
                Icons.phone_outlined,
                'Contact Number',
                pass.contactNumber ?? '-',
              ),
              _detailRow(
                Icons.category_outlined,
                'Visitor Type',
                _formatValue(pass.visitorType),
              ),
              _detailRow(
                Icons.confirmation_number_outlined,
                'Six-Digit Passcode',
                pass.passcode ?? '-',
              ),
              _detailRow(
                Icons.event_outlined,
                'Visit Date',
                _formatDateString(pass.visitDate),
              ),
              _detailRow(
                Icons.access_time_rounded,
                'Start Time',
                pass.startTime ?? '-',
              ),
              _detailRow(
                Icons.timer_outlined,
                'Valid For',
                pass.expiresAt == null ? '-' : _formatDate(pass.expiresAt),
              ),
              const SizedBox(height: 10),
              const Text(
                'Destination Details',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _detailRow(
                Icons.apartment_rounded,
                'Destination',
                pass.destination,
              ),
              _detailRow(
                Icons.location_on_outlined,
                'Access Location',
                _formatValue(pass.accessLocation),
              ),
              _detailRow(
                Icons.notes_rounded,
                'Visit Purpose',
                pass.visitPurpose ?? '-',
              ),
              _detailRow(
                Icons.person_pin_circle_outlined,
                'Resident Name',
                pass.residentName ?? '-',
              ),
              _detailRow(
                Icons.phone_in_talk_outlined,
                'Resident Contact',
                pass.residentPhoneNumber ?? '-',
              ),
              const SizedBox(height: 12),
              _detailRow(
                Icons.verified_outlined,
                'Approval Status',
                _formatValue(pass.approvalStatus),
              ),
              _detailRow(
                Icons.info_outline_rounded,
                'Pass Status',
                _formatValue(pass.gatePassStatus),
              ),
              if (hasAction) ...[
                const SizedBox(height: 12),
                Obx(() {
                  final updating = controller.updatingPassId.value == pass.id;

                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: updating
                          ? null
                          : () async {
                              final success = isCheckOut
                                  ? await controller.checkOut(pass)
                                  : await controller.checkIn(pass);

                              if (success && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                      icon: updating
                          ? const SizedBox(
                              height: 19,
                              width: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Icon(
                              isCheckOut
                                  ? Icons.logout_rounded
                                  : Icons.login_rounded,
                            ),
                      label: Text(
                        updating
                            ? 'Please wait...'
                            : isCheckOut
                            ? 'Check Out'
                            : 'Check In',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCheckOut
                            ? const Color(0xFF2E7D32)
                            : AppColors.primary,
                        foregroundColor: AppColors.white,
                        disabledBackgroundColor: AppColors.hint,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _approvalWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFFFD59A)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFB76E00), size: 23),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Approval Required',
                  style: TextStyle(
                    color: Color(0xFF8A5300),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'This Gate Pass is waiting for resident approval. '
                  'Check In is not allowed until it is approved.',
                  style: TextStyle(
                    color: Color(0xFF8A5300),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatValue(String? value) {
    if (value == null || value.isEmpty) return '-';

    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  String _formatDateString(String? value) {
    if (value == null || value.isEmpty) return '-';

    final date = DateTime.tryParse(value);
    if (date == null) return value;

    return _formatDate(date);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/${local.year}, $hour:$minute $period';
  }
}
