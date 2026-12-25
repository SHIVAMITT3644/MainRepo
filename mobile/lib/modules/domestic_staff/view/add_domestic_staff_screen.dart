import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../controller/domestic_staff_controller.dart';
import '../model/domestic_staff_model.dart';

class AddDomesticStaffScreen extends StatefulWidget {
  final String flatId;
  final DomesticStaffModel? staff;

  const AddDomesticStaffScreen({super.key, required this.flatId, this.staff});

  @override
  State<AddDomesticStaffScreen> createState() => _AddDomesticStaffScreenState();
}

class _AddDomesticStaffScreenState extends State<AddDomesticStaffScreen> {
  final _formKey = GlobalKey<FormState>();

  late final DomesticStaffController staffController;

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final workTypeController = TextEditingController();

  DateTime joinedAt = DateTime.now();

  bool get isEditing => widget.staff != null;

  @override
  void initState() {
    super.initState();

    staffController = Get.isRegistered<DomesticStaffController>()
        ? Get.find<DomesticStaffController>()
        : Get.put(DomesticStaffController());

    if (isEditing) {
      final staff = widget.staff!;

      nameController.text = staff.name ?? '';
      mobileController.text = staff.mobileNumber ?? '';
      workTypeController.text = staff.workType ?? '';
      joinedAt = staff.joinedAt ?? DateTime.now();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    workTypeController.dispose();
    super.dispose();
  }

  Future<void> _selectJoinedDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: joinedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        joinedAt = selectedDate;
      });
    }
  }

  Future<void> _saveStaff() async {
    if (!_formKey.currentState!.validate()) return;

    bool success;

    if (isEditing) {
      final staffId = widget.staff!.id;

      if (staffId == null || staffId.isEmpty) return;

      success = await staffController.updateStaff(
        id: staffId,
        name: nameController.text,
        mobileNumber: mobileController.text,
        workType: workTypeController.text,
        joinedAt: joinedAt,
      );
    } else {
      success = await staffController.addStaff(
        flatId: widget.flatId,
        name: nameController.text,
        mobileNumber: mobileController.text,
        workType: workTypeController.text,
        joinedAt: joinedAt,
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLength = 100,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          isEditing ? 'Edit Domestic Staff' : 'Add Domestic Staff',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Staff Information',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter the details of your domestic staff member.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),

                _buildTextField(
                  label: 'Staff Name',
                  hint: 'Enter full name',
                  controller: nameController,
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Enter at least 2 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                _buildTextField(
                  label: 'Mobile Number',
                  hint: 'Enter mobile number',
                  controller: mobileController,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 15,
                  validator: (value) {
                    final number = value?.trim() ?? '';

                    if (!RegExp(r'^[0-9]{10,15}$').hasMatch(number)) {
                      return 'Enter a valid 10–15 digit number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                _buildTextField(
                  label: 'Work Type',
                  hint: 'e.g. Maid, Cook, Driver',
                  controller: workTypeController,
                  icon: Icons.work_outline,
                  maxLength: 50,
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Enter the type of work.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                const Text(
                  'Joining Date',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),

                InkWell(
                  onTap: _selectJoinedDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${joinedAt.day.toString().padLeft(2, '0')}/'
                          '${joinedAt.month.toString().padLeft(2, '0')}/'
                          '${joinedAt.year}',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: staffController.isSaving.value
                          ? null
                          : _saveStaff,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: staffController.isSaving.value
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              isEditing ? 'Update Staff' : 'Add Staff',
                              style: const TextStyle(
                                fontSize: 15,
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
      ),
    );
  }
}
