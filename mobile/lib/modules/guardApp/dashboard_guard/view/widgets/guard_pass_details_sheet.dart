import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../controller/guard_dashboard_controller.dart';
import '../../model/guard_gate_pass_model.dart';
import 'guard_detail_tab.dart';
import 'guard_pass_detail_row.dart';
import 'guard_message_dialog.dart';

class GuardPassDetailsSheet extends StatefulWidget {
  final GuardGatePassModel pass;
  final GuardDashboardController controller;

  const GuardPassDetailsSheet({
    super.key,
    required this.pass,
    required this.controller,
  });

  @override
  State<GuardPassDetailsSheet> createState() => _GuardPassDetailsSheetState();
}

class _GuardPassDetailsSheetState extends State<GuardPassDetailsSheet> {
  int selectedTab = 0;

  Future<void> _callResident() async {
    final phoneNumber = widget.pass.residentPhoneNumber?.trim();

    if (phoneNumber == null || phoneNumber.isEmpty) {
      Get.dialog(
        const GuardMessageDialog(
          title: 'Number Unavailable',
          message: 'The flat owner has not registered a mobile number.',
        ),
      );
      return;
    }

    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[\s()-]'), '');

    try {
      final uri = Uri(scheme: 'tel', path: cleanedNumber);

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!launched) {
        Get.dialog(
          const GuardMessageDialog(
            title: 'Unable to Call',
            message: 'Unable to open the phone dialer. Please try again.',
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      Get.dialog(
        const GuardMessageDialog(
          title: 'Unable to Call',
          message: 'Something went wrong while opening the phone dialer.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pass = widget.pass;

    return SafeArea(
      child: SizedBox(
        height: 501,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 42,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Gate Pass Details',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  GuardDetailTab(
                    title: 'Visitor',
                    selected: selectedTab == 0,
                    onTap: () => setState(() => selectedTab = 0),
                  ),
                  const SizedBox(width: 12),
                  GuardDetailTab(
                    title: 'Destination',
                    selected: selectedTab == 1,
                    onTap: () => setState(() => selectedTab = 1),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedTab == 0) ...[
                        GuardPassDetailRow(
                          label: 'Visitor Name',
                          value: pass.visitorName,
                        ),
                        GuardPassDetailRow(
                          label: 'Visitor Type',
                          value: pass.visitorType,
                        ),
                        GuardPassDetailRow(
                          label: 'Contact Number',
                          value: pass.contactNumber,
                        ),
                        GuardPassDetailRow(
                          label: 'Visit Date',
                          value: pass.visitDate,
                        ),
                        GuardPassDetailRow(
                          label: 'Start Time',
                          value: pass.startTime,
                        ),
                        GuardPassDetailRow(
                          label: 'Purpose',
                          value: pass.visitPurpose,
                        ),
                      ] else ...[
                        GuardPassDetailRow(
                          label: 'Destination',
                          value: pass.destination,
                        ),
                        GuardPassDetailRow(
                          label: 'Access Location',
                          value: pass.accessLocation,
                        ),
                        GuardPassDetailRow(
                          label: 'Pass Code',
                          value: pass.passcode,
                        ),
                        GuardPassDetailRow(
                          label: 'Resident Name',
                          value: pass.residentName,
                        ),
                        GuardPassDetailRow(
                          label: 'Resident Number',
                          value: pass.residentPhoneNumber,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _callResident,
                            icon: const Icon(Icons.call_rounded, size: 19),
                            label: const Text(
                              'Call Resident',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.primary,
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 1),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: widget.controller.isMarkingEntry.value
                        ? null
                        : () async {
                            final navigator = Navigator.of(context);

                            final success = await widget.controller.markEntry();

                            if (!mounted) return;

                            if (success) {
                              navigator.pop();

                              Get.dialog(
                                const GuardMessageDialog(
                                  title: 'Entry Successful',
                                  message: 'Visitor entry has been marked successfully.',
                                ),
                              );
                            } else {
                              Get.dialog(
                                const GuardMessageDialog(
                                  title: 'Entry Failed',
                                  message: 'Unable to mark visitor entry. Please try again.',
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: widget.controller.isMarkingEntry.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Mark Entry',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
