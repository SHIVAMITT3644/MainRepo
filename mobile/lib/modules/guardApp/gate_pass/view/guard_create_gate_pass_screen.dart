import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/utils/app_snackbar.dart';
import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_text_field.dart';
import '../../../flat/model/flat_model.dart';
import '../../../flat/service/flat_api_service.dart';
import '../../../gate_pass/model/gate_pass_model.dart';
import '../../../gate_pass/service/gate_pass_api_service.dart';

class GuardCreateGatePassScreen extends StatefulWidget {
  const GuardCreateGatePassScreen({super.key});

  @override
  State<GuardCreateGatePassScreen> createState() =>
      _GuardCreateGatePassScreenState();
}

class _GuardCreateGatePassScreenState extends State<GuardCreateGatePassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _visitorNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _purposeController = TextEditingController();

  final _flatApi = Get.find<FlatApiService>();
  final _gatePassApi = Get.find<GatePassApiService>();

  List<FlatModel> _flats = [];
  FlatModel? _selectedFlat;
  bool _isLoading = true;
  bool _isCreating = false;
  int _validFor = 1;

  late DateTime _createdAt;

  @override
  void initState() {
    super.initState();
    _createdAt = DateTime.now();
    _loadFlats();
  }

  @override
  void dispose() {
    _visitorNameController.dispose();
    _contactController.dispose();
    _purposeController.dispose();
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
      builder: (context) => _FlatSearchSheet(flats: _flats),
    );

    if (selected != null && mounted) {
      setState(() => _selectedFlat = selected);
    }
  }

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _timeString(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  String get _formattedCreatedAt {
    final hour = _createdAt.hour % 12 == 0 ? 12 : _createdAt.hour % 12;
    final minute = _createdAt.minute.toString().padLeft(2, '0');
    final period = _createdAt.hour >= 12 ? 'PM' : 'AM';
    return '${_createdAt.day.toString().padLeft(2, '0')}/'
        '${_createdAt.month.toString().padLeft(2, '0')}/'
        '${_createdAt.year}  $hour:$minute $period';
  }

  Future<void> _createPass() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedFlat?.id == null) {
      AppSnackbar.error(message: 'Please select a destination flat.');
      return;
    }

    setState(() => _isCreating = true);

    try {
      final GatePassModel pass = await _gatePassApi.createGatePass(
        flatId: _selectedFlat!.id!,
        visitorType: 'guest',
        visitorName: _visitorNameController.text.trim(),
        contactNumber: _contactController.text.trim(),
        visitDate: _dateString(_createdAt),
        startTime: _timeString(_createdAt),
        validFor: _validFor,
        accessLocation: 'flat',
        visitPurpose: _purposeController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isCreating = false);
      _showSuccessDialog(pass);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isCreating = false);
      AppSnackbar.error(message: error.toString());
    }
  }

  void _showSuccessDialog(GatePassModel pass) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Gate Pass Created', textAlign: TextAlign.center),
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
              pass.passcode ?? 'Pass created successfully',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'The Gate Pass is pending resident approval.',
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

  Widget _validitySelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            const Icon(Icons.timer_outlined, color: AppColors.icon),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Valid for',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              onPressed: _validFor > 1
                  ? () => setState(() => _validFor--)
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: AppColors.primary,
            ),
            Text(
              '$_validFor ${_validFor == 1 ? 'Hour' : 'Hours'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _validFor < 72
                  ? () => setState(() => _validFor++)
                  : null,
              icon: const Icon(Icons.add_circle_outline),
              color: AppColors.primary,
            ),
          ],
        ),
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
          'Create Gate Pass',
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
                  'No occupied flats found. A Gate Pass can only be '
                  'created for an occupied flat.',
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
                    _sectionTitle('Visitor Details'),
                    AppTextField(
                      controller: _visitorNameController,
                      hintText: 'Visitor Name',
                      prefixIcon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          value == null || value.trim().length < 2
                          ? 'Enter visitor name.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _contactController,
                      hintText: 'Visitor Phone Number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) =>
                          value == null ||
                              !RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())
                          ? 'Enter a valid 10-digit mobile number.'
                          : null,
                    ),
                    _sectionTitle('Entry Time'),
                    Padding(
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
                              Icons.access_time_rounded,
                              color: AppColors.icon,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _formattedCreatedAt,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Text(
                              'Creation time',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _sectionTitle('Validity'),
                    _validitySelector(),
                    _sectionTitle('Purpose of Visit'),
                    AppTextField(
                      controller: _purposeController,
                      hintText: 'Enter visit purpose',
                      prefixIcon: Icons.description_outlined,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (value) =>
                          value == null || value.trim().length < 2
                          ? 'Enter visit purpose.'
                          : null,
                    ),
                    const SizedBox(height: 30),
                    AppButton(
                      text: _isCreating ? 'Creating...' : 'Create Gate Pass',
                      onPressed: _isCreating ? null : _createPass,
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

class _FlatSearchSheet extends StatefulWidget {
  final List<FlatModel> flats;

  const _FlatSearchSheet({required this.flats});

  @override
  State<_FlatSearchSheet> createState() => _FlatSearchSheetState();
}

class _FlatSearchSheetState extends State<_FlatSearchSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.flats.where((flat) {
      final query = _query.toLowerCase().replaceAll(' ', '');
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
                controller: _searchController,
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
