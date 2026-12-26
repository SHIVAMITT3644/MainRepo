import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/colors/app_colors.dart';
import '../controller/vehicle_controller.dart';
import '../model/vehicle_model.dart';

class AddVehicleScreen extends StatefulWidget {
  final String flatId;
  final VehicleModel? vehicle;

  const AddVehicleScreen({super.key, required this.flatId, this.vehicle});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();

  final vehicleNumberController = TextEditingController();
  final brandController = TextEditingController();
  final modelController = TextEditingController();
  final colourController = TextEditingController();

  late final VehicleController controller;

  String? selectedVehicleType;

  bool get isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<VehicleController>()
        ? Get.find<VehicleController>()
        : Get.put(VehicleController());

    final vehicle = widget.vehicle;

    if (vehicle != null) {
      selectedVehicleType = vehicle.vehicleType;
      vehicleNumberController.text = vehicle.vehicleNumber ?? '';
      brandController.text = vehicle.brand ?? '';
      modelController.text = vehicle.model ?? '';
      colourController.text = vehicle.colour ?? '';
    }
  }

  @override
  void dispose() {
    vehicleNumberController.dispose();
    brandController.dispose();
    modelController.dispose();
    colourController.dispose();
    super.dispose();
  }

  Future<void> _saveVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedVehicleType == null) {
      Get.snackbar(
        'Required',
        'Please select vehicle type.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    bool success;

    if (isEditing) {
      success = await controller.updateVehicle(
        id: widget.vehicle!.id!,
        vehicleType: selectedVehicleType!,
        vehicleNumber: vehicleNumberController.text.trim(),
        brand: brandController.text.trim(),
        model: modelController.text.trim(),
        colour: colourController.text.trim(),
      );
    } else {
      success = await controller.addVehicle(
        flatId: widget.flatId,
        vehicleType: selectedVehicleType!,
        vehicleNumber: vehicleNumberController.text.trim(),
        brand: brandController.text.trim(),
        model: modelController.text.trim(),
        colour: colourController.text.trim(),
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController textController,
    required String hint,
    required String fieldName,
    int maxLength = 50,
  }) {
    return TextFormField(
      controller: textController,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.characters,
      decoration: _inputDecoration(hint).copyWith(counterText: ''),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $fieldName.';
        }

        if (value.trim().length < 2 && fieldName != 'model') {
          return 'Please enter a valid $fieldName.';
        }

        return null;
      },
    );
  }

  Widget _vehicleTypeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedVehicleType,
      decoration: _inputDecoration('Select vehicle type'),
      items: const [
        DropdownMenuItem(value: 'Car', child: Text('Car')),
        DropdownMenuItem(value: 'Bike', child: Text('Bike')),
        DropdownMenuItem(value: 'Scooter', child: Text('Scooter')),
      ],
      onChanged: (value) {
        setState(() {
          selectedVehicleType = value;
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Please select vehicle type.';
        }
        return null;
      },
    );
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
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: Text(
          isEditing ? 'Edit Vehicle' : 'Add Vehicle',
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
              _fieldLabel('Vehicle Type'),
              _vehicleTypeDropdown(),

              const SizedBox(height: 20),

              _fieldLabel('Vehicle Number'),
              _textField(
                textController: vehicleNumberController,
                hint: 'e.g. BR01AB1234',
                fieldName: 'vehicle number',
                maxLength: 20,
              ),

              const SizedBox(height: 20),

              _fieldLabel('Brand'),
              _textField(
                textController: brandController,
                hint: 'e.g. Honda, Maruti, Hyundai',
                fieldName: 'brand',
              ),

              const SizedBox(height: 20),

              _fieldLabel('Model'),
              _textField(
                textController: modelController,
                hint: 'e.g. Activa, Swift, Creta',
                fieldName: 'model',
              ),

              const SizedBox(height: 20),

              _fieldLabel('Colour'),
              _textField(
                textController: colourController,
                hint: 'e.g. White, Black, Red',
                fieldName: 'colour',
                maxLength: 30,
              ),

              const SizedBox(height: 35),

              Obx(() {
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value ? null : _saveVehicle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: controller.isSaving.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isEditing ? 'Update Vehicle' : 'Save Vehicle',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
