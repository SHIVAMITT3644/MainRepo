import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domestic_staff/controller/domestic_staff_controller.dart';
import '../../domestic_staff/model/domestic_staff_model.dart';
import '../../domestic_staff/view/add_domestic_staff_screen.dart';
import '../../vehicle/controller/vehicle_controller.dart';
import '../../vehicle/model/vehicle_model.dart';
import '../../vehicle/view/add_vehicle_screen.dart';
import '../../../common/colors/app_colors.dart';
import '../../../common/services/session_service.dart';
import '../../../common/utils/app_snackbar.dart';
import '../../dashboard_user/controller/dashboard_user_controller.dart';
import '../../family_member/controller/family_member_controller.dart';
import '../../family_member/model/family_member_model.dart';
import '../../family_member/view/add_family_member_screen.dart';
import '../../flat/controller/flat_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final SessionService sessionService;
  late final FlatController flatController;
  late final FamilyMemberController familyController;
  late final DashboardUserController dashboardController;
  late final VehicleController vehicleController;
  late final DomesticStaffController domesticStaffController;

  @override
  void initState() {
    super.initState();

    sessionService = Get.find<SessionService>();

    flatController = Get.isRegistered<FlatController>()
        ? Get.find<FlatController>()
        : Get.put(FlatController());

    familyController = Get.isRegistered<FamilyMemberController>()
        ? Get.find<FamilyMemberController>()
        : Get.put(FamilyMemberController());

    dashboardController = Get.isRegistered<DashboardUserController>()
        ? Get.find<DashboardUserController>()
        : Get.put(DashboardUserController());

    domesticStaffController = Get.isRegistered<DomesticStaffController>()
        ? Get.find<DomesticStaffController>()
        : Get.put(DomesticStaffController());

    vehicleController = Get.isRegistered<VehicleController>()
        ? Get.find<VehicleController>()
        : Get.put(VehicleController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !sessionService.isLoggedIn) return;

      if (flatController.flats.isEmpty) {
        await flatController.loadMyFlats();
      }

      if (!mounted || !sessionService.isLoggedIn) return;

      final flatId = flatController.selectedFlatId;

      await dashboardController.loadSociety();

      if (!mounted || !sessionService.isLoggedIn) return;

      await familyController.loadFamilyMembers(flatId);

      if (!mounted || !sessionService.isLoggedIn) return;

      await vehicleController.loadVehicles(flatId);

      if (!mounted || !sessionService.isLoggedIn) return;

      await domesticStaffController.loadStaff(flatId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        title: const Text(
          'My Apt Profile 🏡✨',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        final user = sessionService.currentUser.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileCard(
                name: user?.name ?? 'Resident',
                role: user?.role ?? 'Resident',
              ),

              const SizedBox(height: 28),

              _buildSectionTitle('Personal Information'),
              const SizedBox(height: 14),

              _buildPersonalInformation(
                email: user?.email,
                mobile: user?.mobileNumber,
                society: dashboardController.society.value?.name ?? '--',
              ),

              const SizedBox(height: 21),

              _buildFamilySection(),

              const SizedBox(height: 21),

              _buildVehicleSection(),

              const SizedBox(height: 30),

              _buildDomesticStaffSection(),
              const SizedBox(height: 30),
              _buildLogoutButton(),
              const SizedBox(height: 30),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfileCard({required String name, required String role}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 125,
            width: 125,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.softPink,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 5,
              ),
            ),
            child: const Icon(
              Icons.family_restroom_rounded,
              size: 72,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            name,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 12),

          Obx(() {
            final flat = flatController.selectedFlat.value;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                flat == null
                    ? 'Flat not assigned'
                    : 'Block ${flat.blockNumber ?? '-'} • Flat ${flat.flatNumber ?? '-'}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5DF),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFD98A)),
            ),
            child: Text(
              role == 'flatOwner' ? 'Resident' : role,
              style: const TextStyle(
                color: Color(0xFFD99A20),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildPersonalInformation({
    String? email,
    String? mobile,
    required String society,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: email ?? '-',
            iconColor: Colors.blue,
            backgroundColor: const Color(0xFFEAF5FF),
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            icon: Icons.call_outlined,
            label: 'Mobile Number',
            value: mobile ?? '-',
            iconColor: Colors.green,
            backgroundColor: const Color(0xFFEDF8EF),
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            icon: Icons.apartment_rounded,
            label: 'Society',
            value: society,
            iconColor: Colors.orange,
            backgroundColor: const Color(0xFFFFF4E5),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: iconColor, size: 27),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoDivider() {
    return Divider(height: 1, color: Colors.grey.shade300);
  }

  // FAMILY MEMBERS

  Widget _buildFamilySection() {
    return Obx(() {
      final members = familyController.familyMembers;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Family Members (${members.length})'),

          const SizedBox(height: 12),

          if (familyController.isLoading.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else
            Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                ...members.map(_buildFamilyMemberItem),
                _buildAddFamilyMemberButton(),
              ],
            ),
        ],
      );
    });
  }

  Widget _buildAddFamilyMemberButton() {
    return GestureDetector(
      onTap: _openAddFamilyMember,
      child: SizedBox(
        child: Column(
          children: [
            Container(
              height: 51,
              width: 51,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: const Icon(Icons.add, size: 25, color: AppColors.primary),
            ),
            const SizedBox(height: 5),
            const Text(
              'Add New',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyMemberItem(FamilyMemberModel member) {
    return GestureDetector(
      onTap: () => _showFamilyMemberOptions(member),
      child: SizedBox(
        child: Column(
          children: [
            Container(
              height: 51,
              width: 51,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.softPink,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: AppColors.primary,
                size: 25,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              member.name ?? 'Member',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              member.relationWithOwner ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAddFamilyMember() async {
    final flatId = flatController.selectedFlatId;

    if (flatId == null) {
      AppSnackbar.error(message: 'No assigned flat found.');
      return;
    }

    await Get.to(() => AddFamilyMemberScreen(flatId: flatId));
  }

  void _showFamilyMemberOptions(FamilyMemberModel member) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              member.name ?? 'Family Member',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 15),
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Edit Member'),
              onTap: () {
                Get.back();

                final flatId = flatController.selectedFlatId;

                if (flatId == null || member.id == null) {
                  return;
                }

                Get.to(
                  () => AddFamilyMemberScreen(flatId: flatId, member: member),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete Member'),
              onTap: () {
                Get.back();
                _confirmDeleteFamilyMember(member);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteFamilyMember(FamilyMemberModel member) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Family Member?'),
        content: Text('Are you sure you want to delete ${member.name}?'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();

              if (member.id != null) {
                await familyController.deleteFamilyMember(member.id!);
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // VEHICLES AND STAFF

  Widget _buildSectionHeading(String title, String action, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle(title),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySection({required IconData icon, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 25, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSection() {
    return Obx(() {
      final vehicles = vehicleController.vehicles;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeading('My Vehicles', 'Add Vehicle', _openAddVehicle),
          const SizedBox(height: 14),

          if (vehicleController.isLoading.value)
            const Center(child: CircularProgressIndicator())
          else if (vehicles.isEmpty)
            _buildEmptySection(
              icon: Icons.directions_car_outlined,
              message: 'No vehicles added yet.',
            )
          else
            ...vehicles.map((vehicle) => _buildVehicleCard(vehicle)),
        ],
      );
    });
  }

  Widget _buildVehicleCard(VehicleModel vehicle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              vehicle.vehicleType == 'Car'
                  ? Icons.directions_car_outlined
                  : Icons.two_wheeler,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.vehicleNumber ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vehicle.brand ?? ''} ${vehicle.model ?? ''}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 3),
                Text(
                  '${vehicle.vehicleType ?? ''} • ${vehicle.colour ?? ''}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => _showVehicleOptions(vehicle),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddVehicle() async {
    final flatId = flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      AppSnackbar.error(message: 'No assigned flat found.');
      return;
    }

    await Get.to(() => AddVehicleScreen(flatId: flatId));
  }

  void _showVehicleOptions(VehicleModel vehicle) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Vehicle'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _editVehicle(vehicle);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Delete Vehicle',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDeleteVehicle(vehicle);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editVehicle(VehicleModel vehicle) async {
    final flatId = flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      AppSnackbar.error(message: 'No assigned flat found.');
      return;
    }

    await Get.to(() => AddVehicleScreen(flatId: flatId, vehicle: vehicle));
  }

  void _confirmDeleteVehicle(VehicleModel vehicle) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: const Text('Are you sure you want to delete this vehicle?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                if (vehicle.id != null) {
                  await vehicleController.deleteVehicle(vehicle.id!);
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDomesticStaffSection() {
    return Obx(() {
      final staffMembers = domesticStaffController.staffMembers;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle('My Staff'),
              TextButton.icon(
                onPressed: _openAddDomesticStaff,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Staff'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (domesticStaffController.isLoading.value)
            const Center(child: CircularProgressIndicator())
          else if (staffMembers.isEmpty)
            _buildEmptySection(
              icon: Icons.people_outline_rounded,
              message: 'No domestic staff added yet.',
            )
          else
            ...staffMembers.map((staff) => _buildDomesticStaffCard(staff)),
        ],
      );
    });
  }

  Widget _buildDomesticStaffCard(DomesticStaffModel staff) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.name ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  staff.workType ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 3),
                Text(
                  staff.mobileNumber ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => _showDomesticStaffOptions(staff),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddDomesticStaff() async {
    final flatId = flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      AppSnackbar.error(message: 'No assigned flat found.');
      return;
    }

    await Get.to(() => AddDomesticStaffScreen(flatId: flatId));
  }

  Future<void> _editDomesticStaff(DomesticStaffModel staff) async {
    final flatId = flatController.selectedFlatId;

    if (flatId == null || flatId.isEmpty) {
      AppSnackbar.error(message: 'No assigned flat found.');
      return;
    }

    await Get.to(() => AddDomesticStaffScreen(flatId: flatId, staff: staff));
  }

  void _showDomesticStaffOptions(DomesticStaffModel staff) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Staff'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _editDomesticStaff(staff);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Delete Staff',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDeleteDomesticStaff(staff);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteDomesticStaff(DomesticStaffModel staff) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Domestic Staff'),
          content: Text(
            'Are you sure you want to delete ${staff.name ?? 'this staff member'}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                if (staff.id != null) {
                  await domesticStaffController.deleteStaff(staff.id!);
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLogoutButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () async {
          await sessionService.clearSession();
          Get.offAllNamed('/login');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: const Text(
          'Logout',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
