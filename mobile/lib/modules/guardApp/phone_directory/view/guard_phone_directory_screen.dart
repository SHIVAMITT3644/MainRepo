import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/colors/app_colors.dart';
import '../../../../common/utils/app_snackbar.dart';
import '../../../../common/widgets/app_header.dart';
import '../../../../modules/flat/model/flat_model.dart';
import '../../../../modules/flat/service/flat_api_service.dart';

class GuardPhoneDirectoryScreen extends StatefulWidget {
  const GuardPhoneDirectoryScreen({super.key});

  @override
  State<GuardPhoneDirectoryScreen> createState() =>
      _GuardPhoneDirectoryScreenState();
}

class _GuardPhoneDirectoryScreenState extends State<GuardPhoneDirectoryScreen> {
  final FlatApiService _apiService = FlatApiService();
  final TextEditingController _searchController = TextEditingController();

  List<FlatModel> _flats = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadFlats();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFlats() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final result = await _apiService.getAllFlats();

      if (!mounted) return;

      setState(() {
        _flats = result.where((flat) {
          final occupied = flat.status?.toLowerCase() == 'occupied';
          return occupied &&
              flat.ownerId != null &&
              flat.ownerName?.trim().isNotEmpty == true;
        }).toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      AppSnackbar.error(message: 'Unable to load phone directory.');
      debugPrint('Guard phone directory error: $error');
    }
  }

  List<FlatModel> get _filteredFlats {
    final query = _searchQuery.replaceAll(RegExp(r'[^0-9]'), '');

    if (query.isEmpty) return _flats;

    return _flats.where((flat) {
      final block = flat.blockNumber ?? '';
      final flatNumber = flat.flatNumber ?? '';
      final combinedNumber = '$block$flatNumber';

      return combinedNumber.contains(query);
    }).toList();
  }

  Future<void> _callOwner(String? number) async {
    final phone = number?.trim();

    if (phone == null || phone.isEmpty) {
      AppSnackbar.error(message: 'Owner phone number is not available.');
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        AppSnackbar.error(message: 'Unable to open phone dialer.');
      }
    } catch (error) {
      AppSnackbar.error(message: 'Unable to open phone dialer.');
      debugPrint('Phone dialer error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final flats = _filteredFlats;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9FC),
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(75),
        child: AppHeader(
          title: 'Phone Directory',
          subtitle: 'Society residents',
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
              keyboardType: TextInputType.number,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Search by block + flat (e.g. 01101)',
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
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : flats.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _loadFlats,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: flats.length,
                      separatorBuilder: (_, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _buildOwnerCard(flats[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerCard(FlatModel flat) {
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
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.softPink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  flat.ownerName ?? 'Owner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _flatInfo('Block', flat.blockNumber),
              const SizedBox(width: 22),
              _flatInfo('Flat No.', flat.flatNumber),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              const Icon(
                Icons.phone_rounded,
                color: AppColors.textSecondary,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  flat.ownerMobileNumber?.isNotEmpty == true
                      ? flat.ownerMobileNumber!
                      : 'Phone number unavailable',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () => _callOwner(flat.ownerMobileNumber),
                icon: const Icon(Icons.call_rounded, size: 17),
                label: const Text('Call'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _flatInfo(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value ?? '-',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.48,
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
                  Icons.contact_phone_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'No residents found',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Try another block and flat number.'
                    : 'Occupied flats with owner details will appear here.',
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
