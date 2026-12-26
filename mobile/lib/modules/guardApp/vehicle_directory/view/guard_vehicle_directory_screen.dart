import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/utils/app_snackbar.dart';
import '../../../../common/widgets/app_header.dart';
import '../../../../modules/vehicle/model/vehicle_model.dart';
import '../../../../modules/vehicle/service/vehicle_api_service.dart';

class GuardVehicleDirectoryScreen extends StatefulWidget {
  const GuardVehicleDirectoryScreen({super.key});

  @override
  State<GuardVehicleDirectoryScreen> createState() =>
      _GuardVehicleDirectoryScreenState();
}

class _GuardVehicleDirectoryScreenState
    extends State<GuardVehicleDirectoryScreen>
    with SingleTickerProviderStateMixin {
  final VehicleApiService _apiService = VehicleApiService();
  final TextEditingController _searchController = TextEditingController();

  late final TabController _tabController;

  List<VehicleModel> _vehicles = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadVehicles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadVehicles() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final result = await _apiService.getAllVehicles();

      if (!mounted) return;

      setState(() {
        _vehicles = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      AppSnackbar.error(message: 'Unable to load vehicle directory.');
      debugPrint('Guard vehicle directory error: $error');
    }
  }

  List<VehicleModel> get _filteredVehicles {
    final query = _searchQuery.trim().toUpperCase();

    return _vehicles.where((vehicle) {
      final numberMatches =
          query.isEmpty ||
          (vehicle.vehicleNumber ?? '').toUpperCase().contains(query);

      if (!numberMatches) return false;

      switch (_tabController.index) {
        case 1:
          return vehicle.vehicleType == 'Bike' ||
              vehicle.vehicleType == 'Scooter';
        case 2:
          return vehicle.vehicleType == 'Car';
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _callOwner(String? number) async {
    final phone = number?.trim();

    if (phone == null || phone.isEmpty) {
      AppSnackbar.error(message: 'Owner phone number is not available.');
      return;
    }

    try {
      final launched = await launchUrl(
        Uri(scheme: 'tel', path: phone),
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        AppSnackbar.error(message: 'Unable to open phone dialer.');
      }
    } catch (error) {
      AppSnackbar.error(message: 'Unable to open phone dialer.');
      debugPrint('Vehicle owner dialer error: $error');
    }
  }

  void _showVehicleInfo(VehicleModel vehicle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => _VehicleInfoSheet(
        vehicle: vehicle,
        onCallOwner: () => _callOwner(vehicle.ownerMobileNumber),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _filteredVehicles;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(75),
        child: AppHeader(
          title: 'Vehicle',
          subtitle: 'Society vehicle directory',
          isPrefixPresent: false,
          showBackButton: true,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: TextField(
              controller: _searchController,
              textCapitalization: TextCapitalization.characters,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Search by vehicle number',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primary,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                onTap: (_) => setState(() {}),
                indicator: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(10),
                ),
                dividerColor: AppColors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: '2 Wheeler'),
                  Tab(text: '4 Wheeler'),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : vehicles.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _loadVehicles,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      itemCount: vehicles.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _buildVehicleCard(vehicles[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(VehicleModel vehicle) {
    final isCar = vehicle.vehicleType == 'Car';
    final vehicleName = [
      vehicle.brand,
      vehicle.model,
    ].where((value) => value?.trim().isNotEmpty == true).join(' ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCar
                      ? Icons.directions_car_rounded
                      : Icons.two_wheeler_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicleName.isEmpty ? 'Vehicle' : vehicleName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.vehicleType ?? 'Vehicle',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                vehicle.vehicleNumber ?? '-',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  vehicle.ownerName ?? 'Owner unavailable',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.home_outlined,
                color: AppColors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Block ${vehicle.blockNumber ?? '-'}  •  Flat ${vehicle.flatNumber ?? '-'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showVehicleInfo(vehicle),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'View Info',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.45,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'No vehicles found',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Try another vehicle number.'
                    : 'Registered society vehicles will appear here.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VehicleInfoSheet extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onCallOwner;

  const _VehicleInfoSheet({required this.vehicle, required this.onCallOwner});

  @override
  Widget build(BuildContext context) {
    final isCar = vehicle.vehicleType == 'Car';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  isCar
                      ? Icons.directions_car_rounded
                      : Icons.two_wheeler_rounded,
                  color: AppColors.primary,
                  size: 38,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Center(
              child: Text(
                'Vehicle Information',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 22),
            _sectionTitle('Vehicle Details'),
            _infoRow('Vehicle Type', vehicle.vehicleType),
            _infoRow('Vehicle Number', vehicle.vehicleNumber),
            _infoRow('Brand', vehicle.brand),
            _infoRow('Model', vehicle.model),
            _infoRow('Colour', vehicle.colour),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: AppColors.border),
            ),
            _sectionTitle('Owner Details'),
            _infoRow('Owner Name', vehicle.ownerName),
            _infoRow('Block Number', vehicle.blockNumber),
            _infoRow('Flat Number', vehicle.flatNumber),
            _infoRow('Mobile Number', vehicle.ownerMobileNumber),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: onCallOwner,
                icon: const Icon(Icons.call_rounded),
                label: const Text(
                  'Call Owner',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              value?.trim().isNotEmpty == true ? value! : '-',
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
