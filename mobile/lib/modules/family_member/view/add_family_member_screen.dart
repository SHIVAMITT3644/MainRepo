import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../controller/family_member_controller.dart';
import '../model/family_member_model.dart';

class AddFamilyMemberScreen extends StatefulWidget {
  final String flatId;
  final FamilyMemberModel? member;

  const AddFamilyMemberScreen({super.key, required this.flatId, this.member});

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _formKey = GlobalKey<FormState>();

  late final FamilyMemberController controller;

  late final TextEditingController nameController;
  late final TextEditingController relationController;
  late final TextEditingController mobileController;

  DateTime? selectedDate;
  String? selectedGender;

  bool get isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();

    controller = Get.find<FamilyMemberController>();

    nameController = TextEditingController(text: widget.member?.name ?? '');

    relationController = TextEditingController(
      text: widget.member?.relationWithOwner ?? '',
    );

    mobileController = TextEditingController(
      text: widget.member?.mobileNumber ?? '',
    );

    selectedDate = widget.member?.dateOfBirth;
    selectedGender = widget.member?.gender;
  }

  @override
  void dispose() {
    nameController.dispose();
    relationController.dispose();
    mobileController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: now.subtract(const Duration(days: 1)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || date == null) return;

    setState(() => selectedDate = date);
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null) {
      Get.snackbar(
        'Required',
        'Please select date of birth.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (selectedGender == null) {
      Get.snackbar(
        'Required',
        'Please select gender.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    bool success;

    if (isEditing) {
      success = await controller.updateFamilyMember(
        id: widget.member!.id!,
        name: nameController.text.trim(),
        relationWithOwner: relationController.text.trim(),
        dateOfBirth: selectedDate!,
        gender: selectedGender!,
        mobileNumber: mobileController.text.trim(),
      );
    } else {
      success = await controller.addFamilyMember(
        flatId: widget.flatId,
        name: nameController.text.trim(),
        relationWithOwner: relationController.text.trim(),
        dateOfBirth: selectedDate!,
        gender: selectedGender!,
        mobileNumber: mobileController.text.trim(),
      );
    }
    debugPrint('ADD FAMILY MEMBER SUCCESS: $success');
    if (success && mounted) {
      debugPrint('NAVIGATING BACK TO PROFILE');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: Text(
          isEditing ? 'Edit Family Member' : 'Add Family Member',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Full Name'),
              _textField(
                controller: nameController,
                hint: 'Enter full name',
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter a valid name.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _fieldLabel('Relation with Owner'),
              _textField(
                controller: relationController,
                hint: 'e.g. Father, Mother, Brother',
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter relation.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _fieldLabel('Date of Birth'),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: _inputDecoration(),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedDate == null
                              ? 'Select date of birth'
                              : '${selectedDate!.day.toString().padLeft(2, '0')}/'
                                    '${selectedDate!.month.toString().padLeft(2, '0')}/'
                                    '${selectedDate!.year}',
                          style: TextStyle(
                            color: selectedDate == null
                                ? Colors.grey
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _fieldLabel('Gender'),
              DropdownButtonFormField<String>(
                initialValue: selectedGender,
                decoration: _inputDecoration(),
                hint: const Text('Select gender'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {
                  setState(() => selectedGender = value);
                },
              ),

              const SizedBox(height: 20),

              _fieldLabel('Mobile Number (Optional)'),
              _textField(
                controller: mobileController,
                hint: 'Enter mobile number',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }

                  if (!RegExp(r'^[0-9]{10,15}$').hasMatch(value.trim())) {
                    return 'Enter 10 to 15 digits.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 35),

              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value ? null : _saveMember,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: controller.isSaving.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            isEditing ? 'Update Member' : 'Add Member',
                            style: const TextStyle(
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

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: _inputDecoration().copyWith(hintText: hint),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
