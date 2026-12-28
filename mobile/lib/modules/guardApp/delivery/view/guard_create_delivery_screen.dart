import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/utils/app_snackbar.dart';
import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_text_field.dart';
import '../../../delivery/model/delivery_model.dart';
import '../../../delivery/service/delivery_api_service.dart';
import '../../../flat/model/flat_model.dart';
import '../../../flat/service/flat_api_service.dart';

class GuardCreateDeliveryScreen extends StatefulWidget {
  const GuardCreateDeliveryScreen({super.key});

  @override
  State<GuardCreateDeliveryScreen> createState() =>
      _GuardCreateDeliveryScreenState();
}

class _GuardCreateDeliveryScreenState extends State<GuardCreateDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _orderIdController = TextEditingController();
  final _deliveryPersonController = TextEditingController();
  final _searchController = TextEditingController();

  final _flatApi = Get.find<FlatApiService>();
  final _deliveryApi = Get.find<DeliveryApiService>();

  final List<String> _popularCompanies = [
    'Flipkart',
    'Swiggy',
    'Zomato',
    'Amazon',
    'Blinkit',
  ];

  List<FlatModel> _flats = [];
  FlatModel? _selectedFlat;
  String? _selectedCompany;
  bool _isLoading = true;
  bool _isRegistering = false;

  @override
  void initState() {
    super.initState();
    _loadFlats();
  }

  @override
  void dispose() {
    _companyController.dispose();
    _orderIdController.dispose();
    _deliveryPersonController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFlats() async {
    try {
      final flats = await _flatApi.getAllFlats();

      if (!mounted) return;

      setState(() {
        _flats = flats
            .where(
              (flat) =>
                  flat.status == 'occupied' &&
                  flat.ownerId != null &&
                  flat.id != null,
            )
            .toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppSnackbar.error(message: 'Unable to load flats.');
    }
  }

  Future<void> _selectFlat() async {
    final selected = await showModalBottomSheet<FlatModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => _DeliveryFlatSearchSheet(flats: _flats),
    );

    if (selected != null && mounted) {
      setState(() => _selectedFlat = selected);
    }
  }

  void _selectCompany(String company) {
    setState(() {
      _selectedCompany = company;
      _companyController.text = company;
    });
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
      return 'Please enter the Delivery ID.';
    }
    return null;
  }

  Future<void> _registerParcel() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFlat?.id == null) {
      AppSnackbar.error(message: 'Please select a destination flat.');
      return;
    }

    setState(() => _isRegistering = true);

    try {
      final DeliveryModel delivery = await _deliveryApi.createDelivery(
        flatId: _selectedFlat!.id!,
        companyName: _companyController.text.trim(),
        orderId: _orderIdController.text.trim(),
        deliveryPersonName: _deliveryPersonController.text.trim().isEmpty
            ? null
            : _deliveryPersonController.text.trim(),
      );

      if (!mounted) return;

      setState(() => _isRegistering = false);
      _showSuccessDialog(delivery);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isRegistering = false);
      AppSnackbar.error(message: error.toString());
    }
  }

  void _showSuccessDialog(DeliveryModel delivery) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Parcel Registered', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.green,
              size: 55,
            ),
            const SizedBox(height: 12),
            Text(
              delivery.companyName ?? 'Delivery',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Delivery ID: ${delivery.orderId ?? '-'}'),
            const SizedBox(height: 10),
            const Text(
              'The parcel has been registered and marked At Gate.',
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
      ),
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

  Widget _flatSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: InkWell(
        onTap: _isLoading || _flats.isEmpty ? null : _selectFlat,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              const Icon(Icons.apartment_rounded, color: AppColors.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _selectedFlat?.displayName ?? 'Search and select a flat',
                  style: TextStyle(
                    color: _selectedFlat == null
                        ? AppColors.hint
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.search_rounded, color: AppColors.icon),
            ],
          ),
        ),
      ),
    );
  }

  Widget _companyChoices() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Wrap(
        spacing: 9,
        runSpacing: 10,
        children: _popularCompanies.map((company) {
          final selected = _selectedCompany == company;

          return ChoiceChip(
            label: Text(company),
            selected: selected,
            onSelected: (_) => _selectCompany(company),
            selectedColor: AppColors.softPink,
            backgroundColor: AppColors.white,
            labelStyle: TextStyle(
              color: selected ? AppColors.primary : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          );
        }).toList(),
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
          'Create Delivery Pass',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _flats.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'No occupied flats found. A delivery can only be '
                  'registered for an occupied flat.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Destination Flat'),
                    _flatSelector(),
                    _sectionTitle('Popular Companies'),
                    _companyChoices(),
                    _sectionTitle('Delivery Details'),
                    AppTextField(
                      controller: _companyController,
                      hintText: 'Company Name',
                      prefixIcon: Icons.business_rounded,
                      textCapitalization: TextCapitalization.words,
                      validator: _validateCompany,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _orderIdController,
                      hintText: 'Delivery ID',
                      prefixIcon: Icons.receipt_long_rounded,
                      validator: _validateOrderId,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _deliveryPersonController,
                      hintText: 'Delivery Person Name (Optional)',
                      prefixIcon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 30),
                    AppButton(
                      text: _isRegistering
                          ? 'Registering...'
                          : 'Register Parcel',
                      onPressed: _isRegistering ? null : _registerParcel,
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _DeliveryFlatSearchSheet extends StatefulWidget {
  final List<FlatModel> flats;

  const _DeliveryFlatSearchSheet({required this.flats});

  @override
  State<_DeliveryFlatSearchSheet> createState() =>
      _DeliveryFlatSearchSheetState();
}

class _DeliveryFlatSearchSheetState extends State<_DeliveryFlatSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase().replaceAll(' ', '');

    final filtered = widget.flats.where((flat) {
      final block = (flat.blockNumber ?? '').toLowerCase();
      final number = (flat.flatNumber ?? '').toLowerCase();
      final display = flat.displayName.toLowerCase().replaceAll(' ', '');

      return block.contains(query) ||
          number.contains(query) ||
          display.contains(query);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Select Destination Flat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search block or flat number',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No matching flats found.'))
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final flat = filtered[index];

                          return ListTile(
                            leading: const Icon(
                              Icons.apartment_rounded,
                              color: AppColors.primary,
                            ),
                            title: Text(flat.displayName),
                            subtitle: Text(flat.ownerName ?? 'Occupied flat'),
                            onTap: () => Navigator.of(context).pop(flat),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
