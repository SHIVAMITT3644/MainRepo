import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_text_field.dart';
import '../../flat/model/flat_model.dart';
import '../controller/delivery_controller.dart';

class DeliveryFormScreen extends StatefulWidget {
  const DeliveryFormScreen({super.key});

  @override
  State<DeliveryFormScreen> createState() => _DeliveryFormScreenState();
}

class _DeliveryFormScreenState extends State<DeliveryFormScreen> {
  late final DeliveryController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(DeliveryController());
  }

  String? _validateCompany(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select or enter a company name.';
    }
    if (value.trim().length < 2) {
      return 'Company name must contain at least 2 characters.';
    }
    return null;
  }

  String? _validateOrderId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your Order ID.';
    }
    return null;
  }

  String? _validateOtp(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    if (!RegExp(r'^[0-9]{4,8}$').hasMatch(value.trim())) {
      return 'OTP must contain 4 to 8 digits.';
    }
    return null;
  }

  Future<void> _createDelivery() async {
    final delivery = await controller.createDelivery();

    if (!mounted || delivery == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Delivery Created',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 55,
              ),
              const SizedBox(height: 15),
              Text(
                delivery.companyName ?? 'Delivery',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text('Order ID: ${delivery.orderId ?? '-'}'),
              const SizedBox(height: 8),
              const Text(
                'Your delivery has been registered successfully.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text(
                'Done',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 22, 25, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _companyGrid() {
    return Obx(() {
      final selectedCompany = controller.selectedCompanyName.value;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.popularCompanies.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final company = controller.popularCompanies[index];
            final name = company['name'] as String;
            final icon = company['icon'] as IconData;
            final isSelected = selectedCompany == name;

            return InkWell(
              onTap: () {
                controller.selectCompany(name);
                controller.formKey.currentState?.validate();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.softPink
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 29,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _flatSelection() {
    return Obx(() {
      if (controller.flats.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Text(
            'No assigned flat found. You cannot create a delivery.',
            style: TextStyle(color: Colors.red),
          ),
        );
      }

      if (controller.flats.length == 1) {
        return _flatDisplay(controller.flats.first);
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: DropdownButtonFormField<FlatModel>(
          initialValue: controller.selectedFlat.value,
          isExpanded: true,
          decoration: _fieldDecoration(
            Icons.apartment_rounded,
            'Select destination flat',
          ),
          items: controller.flats.map((flat) {
            return DropdownMenuItem<FlatModel>(
              value: flat,
              child: Text(flat.displayName),
            );
          }).toList(),
          onChanged: controller.selectFlat,
          validator: (value) =>
              value == null ? 'Please select a flat.' : null,
        ),
      );
    });
  }

  Widget _flatDisplay(FlatModel flat) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.apartment_rounded,
              color: AppColors.icon,
            ),
            const SizedBox(width: 12),
            Text(
              flat.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(IconData icon, String hint) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.icon),
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Create Delivery',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        return Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Destination Flat'),
                _flatSelection(),

                _sectionTitle('Popular Companies'),
                _companyGrid(),

                _sectionTitle('Delivery Details'),
                AppTextField(
                  controller: controller.companyNameController,
                  hintText: 'Company Name',
                  prefixIcon: Icons.business_rounded,
                  textCapitalization: TextCapitalization.words,
                  validator: _validateCompany,
                ),

                const SizedBox(height: 14),

                AppTextField(
                  controller: controller.orderIdController,
                  hintText: 'Enter Order ID',
                  prefixIcon: Icons.receipt_long_rounded,
                  validator: _validateOrderId,
                ),

                const SizedBox(height: 14),

                AppTextField(
                  controller: controller.otpController,
                  hintText: 'OTP (Optional)',
                  prefixIcon: Icons.password_rounded,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  validator: _validateOtp,
                ),

                const SizedBox(height: 30),

                Obx(() => AppButton(
                  text: controller.isCreating.value
                      ? 'Creating...'
                      : 'Create Delivery',
                  onPressed: controller.isCreating.value ||
                          controller.flats.isEmpty
                      ? null
                      : _createDelivery,
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  width: double.infinity,
                )),
              ],
            ),
          ),
        );
      }),
    );
  }
}
