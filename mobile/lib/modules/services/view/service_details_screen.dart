
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../flat/controller/flat_controller.dart';
import '../controller/service_providers_controller.dart';
import '../model/service_model.dart';
import '../model/service_provider_model.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailsScreen({
    super.key,
    required this.service,
  });

  @override
  State<ServiceDetailsScreen> createState() =>
      _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final ServiceProvidersController controller =
      Get.put(ServiceProvidersController());

  final FlatController flatController =
      Get.put(FlatController());

  static const Color primaryColor = Color(0xFFE91E63);
  static const Color backgroundColor = Color(0xFFFAF9FC);
  static const Color goldColor = Color(0xFFFFB300);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadScreenData();
    });
  }

  Future<void> _loadScreenData() async {
    // First get the logged-in user's assigned flat.
    await flatController.loadMyFlats();

    // Then load the providers.
    final serviceId = widget.service.id;

    if (serviceId != null && serviceId.isNotEmpty) {
      await controller.loadProviders(serviceId: serviceId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: 28,
          ),
        ),
        title: Text(
          widget.service.name ?? '-',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 21,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(15, 24, 15, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfessionalBanner(),
              const SizedBox(height: 21),
              _buildProviderHeading(),
              const SizedBox(height: 11),

              if (flatController.isLoading.value ||
                  controller.isLoading.value)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  ),
                )
              else if (controller.errorMessage.value.isNotEmpty)
                _buildMessage(controller.errorMessage.value)
              else if (controller.providers.isEmpty)
                _buildMessage(
                  'No providers available currently.',
                )
              else
                ...controller.providers.map(
                  (provider) => Padding(
                    padding: const EdgeInsets.only(bottom: 26),
                    child: _buildProviderCard(provider),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfessionalBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFF1DDE5),
          width: 1.3,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: const BoxDecoration(
              color: Color(0xFFFCE8F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.handyman,
              color: primaryColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find the right professional',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  widget.service.description ?? '-',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProviderHeading() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Available Providers',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Container(
          height: 31,
          width: 31,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFFCE8F0),
            shape: BoxShape.circle,
          ),
          child: Text(
            '${controller.providers.length}',
            style: const TextStyle(
              fontSize: 11,
              color: primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProviderCard(ServiceProviderModel provider) {
    final name = provider.personName ?? '--';
    final initials = _getInitials(name);

    final selectedService = provider.services?.firstWhereOrNull(
      (item) => item.serviceId == widget.service.id,
    );

    final price = selectedService?.basePrice;
    final rating = provider.overallRating ?? 0.0;
    final reviews = provider.numberOfReviews ?? 0;

    final myReview = controller.getMyReview(provider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFF0F0F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 41,
                width: 41,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE8F0),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFF4DCE5),
                  ),
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 17,
                    color: primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: goldColor,
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '$reviews reviews',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (price != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4FC),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    '₹${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF7774C9),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildRateButton(
                  provider,
                  myReview,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildCallButton(provider),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRateButton(
    ServiceProviderModel provider,
    ProviderRatingModel? myReview,
  ) {
    final hasReviewed = myReview != null;

    return OutlinedButton.icon(
      onPressed: () {
        if (flatController.selectedFlatId == null) {
          Get.snackbar(
            'Flat unavailable',
            'No flat is assigned to your account.',
          );
          return;
        }

        if (hasReviewed) {
          _showMyReviewDialog(provider, myReview);
        } else {
          _showRatingDialog(provider);
        }
      },
      icon: Icon(
        hasReviewed ? Icons.rate_review : Icons.star,
        color: const Color(0xFFEF6C00),
        size: 21,
      ),
      label: Text(
        hasReviewed ? 'See my review' : 'Rate',
        maxLines: 1,
        style: const TextStyle(
          color: Color(0xFFEF6C00),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFFFFAE9),
        side: const BorderSide(
          color: Color(0xFFF2E3A1),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    );
  }

  Widget _buildCallButton(ServiceProviderModel provider) {
    return ElevatedButton.icon(
      onPressed: () => _callProvider(provider),
      icon: const Icon(
        Icons.call,
        color: Colors.white,
        size: 21,
      ),
      label: const Text(
        'Call',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    );
  }

  Future<void> _callProvider(
    ServiceProviderModel provider,
  ) async {
    final phone = provider.contactNumber;

    if (phone == null || phone.trim().isEmpty) {
      Get.snackbar(
        'Contact unavailable',
        'Phone number is not available.',
      );
      return;
    }

    final cleanedPhone = phone.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    final uri = Uri(
      scheme: 'tel',
      path: cleanedPhone,
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        Get.snackbar(
          'Error',
          'Unable to open phone dialer.',
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to open phone dialer.',
      );
    }
  }

  // Dialog for submitting a new rating and review.
  void _showRatingDialog(ServiceProviderModel provider) {
    int selectedRating = 3;
    bool isSubmitting = false;

    final reviewController = TextEditingController();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 30,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(21),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  22,
                  25,
                  22,
                  22,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Rate ${provider.personName ?? 'Provider'}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Automatically assigned flat.
                      Text(
                        'Your assigned flat: '
                        '${flatController.selectedFlat.value?.displayName ?? '-'}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFAEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFF0E9CD),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'How was your experience?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                              children: List.generate(5, (index) {
                                final starNumber = index + 1;

                                return GestureDetector(
                                  onTap: isSubmitting
                                      ? null
                                      : () {
                                          setDialogState(() {
                                            selectedRating = starNumber;
                                          });
                                        },
                                  child: Icon(
                                    starNumber <= selectedRating
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: goldColor,
                                    size: 30,
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '$selectedRating out of 5 stars',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      TextField(
                        controller: reviewController,
                        maxLines: 3,
                        maxLength: 300,
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          hintText: 'Write your review (optional)...',
                          alignLabelWithHint: true,
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0xFFF8F8F8),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                      Navigator.pop(dialogContext);
                                    },
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      if (provider.id == null ||
                                          provider.id!.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'Provider information not found.',
                                        );
                                        return;
                                      }

                                      final flatId =
                                          flatController.selectedFlatId;

                                      if (flatId == null ||
                                          flatId.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'No flat is assigned to your account.',
                                        );
                                        return;
                                      }

                                      setDialogState(() {
                                        isSubmitting = true;
                                      });

                                      final success =
                                          await controller.submitRating(
                                        providerId: provider.id!,
                                        rating: selectedRating,
                                        review:
                                            reviewController.text.trim(),
                                      );

                                      if (!dialogContext.mounted) return;

                                      if (success) {
                                        Navigator.pop(dialogContext);
                                      } else {
                                        setDialogState(() {
                                          isSubmitting = false;
                                        });
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                disabledBackgroundColor:
                                    primaryColor.withValues(alpha: 0.5),
                                elevation: 0,
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      height: 19,
                                      width: 19,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Submit',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      reviewController.dispose();
    });
  }

  // Read-only dialog showing this user's submitted review.
  void _showMyReviewDialog(
    ServiceProviderModel provider,
    ProviderRatingModel review,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 30,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(21),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.rate_review,
                  color: primaryColor,
                  size: 35,
                ),
                const SizedBox(height: 12),
                Text(
                  'Your review for ${provider.personName ?? 'Provider'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < (review.rating ?? 0).round()
                          ? Icons.star
                          : Icons.star_border,
                      color: goldColor,
                      size: 30,
                    );
                  }),
                ),

                const SizedBox(height: 8),

                Text(
                  '${review.rating ?? 0} out of 5 stars',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    review.review?.trim().isNotEmpty == true
                        ? review.review!
                        : 'No written review was added.',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ),

                if (review.createdAt != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Submitted on '
                    '${review.createdAt!.day}/'
                    '${review.createdAt!.month}/'
                    '${review.createdAt!.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.grey,
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
