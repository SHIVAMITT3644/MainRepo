import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_text_field.dart';
import '../controller/delivery_controller.dart';
import '../model/delivery_model.dart';

class DeliveryDetailsScreen extends StatefulWidget {
  final DeliveryModel delivery;

  const DeliveryDetailsScreen({
    super.key,
    required this.delivery,
  });

  @override
  State<DeliveryDetailsScreen> createState() =>
      _DeliveryDetailsScreenState();
}

class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen> {
  final DeliveryController controller = Get.find<DeliveryController>();
  final TextEditingController otpController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  Future<void> _updateOtp() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final deliveryId = widget.delivery.id;

    if (deliveryId == null) {
      return;
    }

    final success = await controller.updateDeliveryOtp(
      deliveryId: deliveryId,
      otp: otpController.text.trim(),
    );

    if (success && mounted) {
      setState(() {});
      otpController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final delivery = controller.deliveries.firstWhere(
      (item) => item.id == widget.delivery.id,
      orElse: () => widget.delivery,
    );

    final hasOtp = delivery.otp?.isNotEmpty == true;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: const Text(
          'Delivery Details',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(25, 35, 25, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow(
                'Company',
                delivery.companyName ?? '-',
              ),
              const SizedBox(height: 35),
              _detailRow(
                'Order ID',
                delivery.orderId?.isNotEmpty == true
                    ? delivery.orderId!
                    : '-',
              ),
              const SizedBox(height: 35),
              _detailRow(
                'Status',
                (delivery.deliveryStatus ?? '-').toUpperCase(),
              ),
              const SizedBox(height: 35),

              if (hasOtp)
                _detailRow('OTP', delivery.otp!)
              else ...[
                const Text(
                  'Missing OTP',
                  style: TextStyle(
                    fontSize: 17,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 15),
                Form(
                  key: formKey,
                  child: AppTextField(
                    controller: otpController,
                    hintText: 'Enter OTP from Delivery App',
                    prefixIcon: Icons.password_rounded,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter OTP.';
                      }

                      if (value.trim().length < 4) {
                        return 'OTP must contain at least 4 digits.';
                      }

                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 25),
                Obx(
                  () => AppButton(
                    text: controller.isUpdatingOtp.value
                        ? 'Updating...'
                        : 'Update OTP',
                    onPressed: controller.isUpdatingOtp.value
                        ? null
                        : _updateOtp,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    width: double.infinity,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 15),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
