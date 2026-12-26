
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../common/colors/app_colors.dart';

class DashboardBannerCarousel extends StatefulWidget {
  const DashboardBannerCarousel({super.key});

  @override
  State<DashboardBannerCarousel> createState() =>
      _DashboardBannerCarouselState();
}

class _DashboardBannerCarouselState
    extends State<DashboardBannerCarousel> {
  final PageController _pageController = PageController();

  final List<String> _banners = [
    'assets/images/banner1.jpeg',
    'assets/images/banner2.jpeg',
    'assets/images/banner3.jpeg',
    'assets/images/banner4.jpeg',
  ];

  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) {
        if (!_pageController.hasClients) return;

        _currentIndex = (_currentIndex + 1) % _banners.length;

        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 180,
            width: double.infinity,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _banners.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Image.asset(
                  _banners[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.softPink,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 31,
                        color: AppColors.primary,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) {
              final isActive = _currentIndex == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 11 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(100),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}