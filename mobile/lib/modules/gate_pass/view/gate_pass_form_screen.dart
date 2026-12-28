
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../../../common/utils/app_snackbar.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../../../common/widgets/app_button.dart';
import '../../../common/widgets/app_text_field.dart';
import '../controller/gate_pass_controller.dart';
import '../../flat/model/flat_model.dart';
import '../model/gate_pass_model.dart';

class GatePassFormScreen extends StatefulWidget {
  final String visitorType;

  const GatePassFormScreen({
    super.key,
    required this.visitorType,
  });

  @override
  State<GatePassFormScreen> createState() =>
      _GatePassFormScreenState();
}

class _GatePassFormScreenState extends State<GatePassFormScreen> {
  late final GatePassController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<GatePassController>();
    controller.selectVisitorType(widget.visitorType);
  }

  Future<void> _pickContact() async {
  try {
    final permission =
        await FlutterContacts.permissions.request(PermissionType.read);

    if (permission != PermissionStatus.granted) {
      AppSnackbar.error(
        message: 'Contacts permission is required to select phone numbers.',
      );
      return;
    }

    final contact = await FlutterContacts.native.showPicker(
      properties: {ContactProperty.phone},
    );

    if (contact == null) return;

    controller.visitorNameController.text =
        contact.displayName ?? '';

    if (contact.phones.isNotEmpty) {
      controller.contactNumberController.text =
          contact.phones.first.number
              .replaceAll(RegExp(r'\D'), '')
              .replaceFirst(RegExp(r'^91(?=\d{10}$)'), '');
    }
  } catch (error) {
    AppSnackbar.error(
      message: 'Unable to select contact. Please enter details manually.',
    );
    debugPrint('Contact picker error: $error');
  }
}

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: controller.visitDate.value,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      controller.setVisitDate(date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: controller.startTime.value,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      controller.setStartTime(time);
    }
  }

  Future<void> _createGatePass() async {
    final gatePass = await controller.createGatePass();

    if (!mounted || gatePass == null) return;

    _showCreatedDialog(gatePass);
  }

  void _showCreatedDialog(GatePassModel gatePass) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Gate Pass Created',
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
              const Text('Your passcode is'),
              const SizedBox(height: 8),
              Text(
                gatePass.passcode ?? '------',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 5,
                  color: AppColors.primary,
                ),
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

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter visitor name.';
    }
    return null;
  }

  String? _validateContact(String? value) {
    if (value == null || !RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit mobile number.';
    }
    return null;
  }

  String? _validatePurpose(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter visit purpose.';
    }
    return null;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 20, 25, 10),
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

  Widget _dateTimeField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: AppColors.icon, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _flatSelection() {
    return Obx(() {
      if (controller.flats.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Text(
            'No assigned flat found. You cannot create a Gate Pass.',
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
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    IconData icon,
    String hint,
  ) {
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

  Widget _validityControl() {
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.timer_outlined,
              color: AppColors.icon,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Valid for',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: controller.decreaseValidity,
              icon: const Icon(Icons.remove_circle_outline),
              color: AppColors.primary,
            ),
            Text(
              '${controller.validFor.value} ${controller.validFor.value == 1 ? 'Hour' : 'Hours'}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            IconButton(
              onPressed: controller.increaseValidity,
              icon: const Icon(Icons.add_circle_outline),
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    ));
  }

  Widget _accessLocation() {
    return Obx(() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Row(
        children: [
          Expanded(
            child: _locationOption(
              'Flat',
              'flat',
              Icons.home_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _locationOption(
              'Lobby',
              'lobby',
              Icons.meeting_room_rounded,
            ),
          ),
        ],
      ),
    ));
  }

  Widget _locationOption(
    String title,
    String value,
    IconData icon,
  ) {
    final selected =
        controller.selectedAccessLocation.value == value;

    return InkWell(
      onTap: () =>
          controller.selectedAccessLocation.value = value,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.softPink
              : AppColors.white,
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.icon,
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = widget.visitorType == 'driver'
        ? 'Driver'
        : widget.visitorType[0].toUpperCase() +
            widget.visitorType.substring(1);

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
        title: Text(
          'Create $categoryName Gate Pass',
          style: const TextStyle(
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

                _sectionTitle('$categoryName Details'),
                AppTextField(
                  controller: controller.visitorNameController,
                  hintText: controller.visitorNameLabel,
                  prefixIcon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  suffixIcon: const Icon(
                    Icons.contacts_rounded,
                    color: AppColors.icon,
                  ),
                  onSuffixIconTap: _pickContact,
                  validator: _validateName,
                ),

                const SizedBox(height: 14),

                AppTextField(
                  controller: controller.contactNumberController,
                  hintText: 'Contact Number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: _validateContact,
                ),

                _sectionTitle('Visit Details'),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Obx(() => _dateTimeField(
                        label: 'Visit Date',
                        value: controller.formattedVisitDate,
                        icon: Icons.calendar_month_rounded,
                        onTap: _pickDate,
                      )),
                      Obx(() => _dateTimeField(
                        label: 'Start Time',
                        value: controller.formattedStartTime,
                        icon: Icons.access_time_rounded,
                        onTap: _pickTime,
                      )),
                    ],
                  ),
                ),

                _sectionTitle('Validity'),
                _validityControl(),

                _sectionTitle('Access Location'),
                _accessLocation(),

                _sectionTitle('Reason for Visit'),
                AppTextField(
                  controller: controller.visitPurposeController,
                  hintText: 'Enter reason for visit',
                  prefixIcon: Icons.description_outlined,
                  textCapitalization: TextCapitalization.sentences,
                  validator: _validatePurpose,
                ),

                const SizedBox(height: 30),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Obx(() => AppButton(
                    text: controller.isCreating.value
                        ? 'Creating...'
                        : 'Create Gate Pass',
                    onPressed: controller.isCreating.value ||
                            controller.flats.isEmpty
                        ? null
                        : _createGatePass,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    width: double.infinity,
                  )),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

