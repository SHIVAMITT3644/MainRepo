import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/colors/app_colors.dart';
import '../../../../delivery/model/delivery_model.dart';
import '../../controller/guard_delivery_controller.dart';

class GuardDeliveryDetailsSheet extends StatelessWidget {
  final DeliveryModel delivery;
  final GuardDeliveryController controller;

  const GuardDeliveryDetailsSheet({
    super.key,
    required this.delivery,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isUpcoming = delivery.deliveryStatus == 'upcoming';

    return SafeArea(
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
                    Icons.local_shipping_rounded,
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
                        delivery.companyName ?? 'Delivery',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Delivery ID: ${delivery.orderId ?? '-'}',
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
            const SizedBox(height: 24),
            const Text(
              'Delivery Details',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            _detailRow(
              Icons.apartment_rounded,
              'Destination Flat',
              'Block ${delivery.flatBlockNumber ?? '-'} · Flat ${delivery.flatNumber ?? '-'}',
            ),
            _detailRow(
              Icons.person_outline_rounded,
              'Delivery Person',
              delivery.deliveryPersonName ?? 'Not provided',
            ),
            _detailRow(
              Icons.shopping_bag_outlined,
              'Company',
              delivery.companyName ?? '-',
            ),
            _detailRow(
              Icons.confirmation_number_outlined,
              'Delivery ID',
              delivery.orderId ?? '-',
            ),
            _detailRow(
              Icons.access_time_rounded,
              'Created At',
              _formatDate(delivery.createdAt),
            ),
            const SizedBox(height: 24),
            Obx(() {
              final updating =
                  controller.updatingDeliveryId.value == delivery.id;

              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: updating
                      ? null
                      : () async {
                          final success = await controller.updateDeliveryStatus(
                            delivery: delivery,
                            status: isUpcoming ? 'at_gate' : 'delivered',
                          );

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
                          isUpcoming
                              ? Icons.login_rounded
                              : Icons.check_circle_rounded,
                        ),
                  label: Text(
                    updating
                        ? 'Please wait...'
                        : isUpcoming
                        ? 'Mark At Gate'
                        : 'Mark Delivered',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isUpcoming
                        ? AppColors.primary
                        : const Color(0xFF2E7D32),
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
        ),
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

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year, $hour:$minute $period';
  }
}
