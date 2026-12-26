
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../profile/view/profile_screen.dart';
import '../../../common/colors/app_colors.dart';
import '../../../common/services/session_service.dart';
import '../../../common/utils/app_texts.dart';
import '../../../common/widgets/app_header.dart';
import '../controller/services_controller.dart';
import '../model/service_model.dart';
import 'service_details_screen.dart';

class ServicesScreen extends StatefulWidget {
  final bool showBackButton;

  const ServicesScreen({
    super.key,
    this.showBackButton = false,
  });

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final ServicesController controller = Get.find<ServicesController>();
  final SessionService sessionService = Get.find<SessionService>();

  late final TextEditingController searchController;

  @override
  void initState() {
    super.initState();

    // Restore the previous search text.
    searchController = TextEditingController(
      text: controller.searchQuery.value,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppHeader(
              title: AppTexts.services,
              subtitle: AppTexts.serviceHeader,
              isPrefixPresent: false,
              showBackButton: widget.showBackButton,
              onProfileTap: () {
  Get.to(() => ProfileScreen());
},
              onLogoutTap: () async {
                await sessionService.clearSession();
                Get.offAllNamed('/login');
              },
            ),
      body: RefreshIndicator(
        onRefresh: controller.loadServices,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBanner(),
              const SizedBox(height: 22),
              _buildSearchField(),
              const SizedBox(height: 24),
              _buildSectionTitle(),
              const SizedBox(height: 16),
              _buildServicesList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTexts.quickService,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTexts.societyService,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppTexts.descService,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        controller.searchQuery.value = value;
      },
      decoration: InputDecoration(
        hintText: 'Search services...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Obx(
          () => controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    controller.searchQuery.value = '';
                  },
                  icon: const Icon(Icons.close),
                )
              : const SizedBox.shrink(),
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(21),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Text(
      'Available Services',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildServicesList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(30),
            child: CircularProgressIndicator(),
          ),
        );
      }

      final services = controller.filteredServices;

      if (services.isEmpty) {
        return _buildEmptyState();
      }

      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: services.map((service) {
          return _buildServiceCard(service);
        }).toList(),
      );
    });
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            Icons.miscellaneous_services_outlined,
            size: 42,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            controller.searchQuery.value.isNotEmpty
                ? 'No services found'
                : 'No services available',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            controller.searchQuery.value.isNotEmpty
                ? 'Try searching with another keyword.'
                : 'Services will appear here when available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

 
Widget _buildServiceCard(ServiceModel service) {
  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () {
      Get.to(
        () => ServiceDetailsScreen(service: service),
      );
    },
    child: Container(
      width: (MediaQuery.of(context).size.width - 52) / 2,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(21),
            ),
            child: Icon(
              Icons.home_repair_service_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  service.description ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                
              ],
            ),
          ),
          SizedBox(width:11),
          Icon(
                    Icons.arrow_forward_ios,
                    size: 11,
                    color: AppColors.primary,
                  ),
        ],
      ),
    ),
  );

  }
}
