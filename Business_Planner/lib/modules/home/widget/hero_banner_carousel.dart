import 'dart:async';
import 'package:flutter/material.dart';

import '../../../app/theme/responsive.dart';

class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({super.key});

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 1.0);
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, String>> slides = [
    {
      'tag': 'AI POWERED',
      'title': 'Create Your\nBusiness Plan',
      'desc': 'Build a professional plan in minutes with AI.',
      'btn': 'Start Planning',
      'image': 'assets/images/ban_1.png',
    },
    {
      'tag': 'MARKET RADAR',
      'title': 'Scan Your\nCompetition',
      'desc': 'Get sharp insights into local market threats.',
      'btn': 'Analyze Now',
      'image': 'assets/images/ban_2.png',
    },
    {
      'tag': 'FINANCE',
      'title': 'Calculate Your\nProfits',
      'desc': 'Accurate forecasts for setup and monthly costs.',
      'btn': 'Check Finance',
      'image': 'assets/images/ban_3.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_controller.hasClients) {
        _currentPage++;
        if (_currentPage >= slides.length) {
          _currentPage = 0;
        }
        _controller.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeInOutQuart,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTabletLayout = MediaQuery.sizeOf(context).width >= 600;
    final bannerHeight = isTabletLayout
        ? context.hp(0.28).clamp(280.0, 420.0)
        : context.hp(0.24).clamp(220.0, 360.0);

    return Column(
      children: [
        Container(
          height: bannerHeight,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.radius(30)),
            child: PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                final slide = slides[index];
                return Padding(
                  padding: EdgeInsets.all(context.gap(8)),
                  child: Image.asset(
                    slide['image']!,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: context.gap(8)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            slides.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.symmetric(horizontal: context.gap(4)),
              width: _currentPage == index ? context.gap(24) : context.gap(8),
              height: context.gap(8),
              decoration: BoxDecoration(
                color: _currentPage == index 
                    ? theme.primaryColor 
                    : (theme.brightness == Brightness.light ? Colors.grey.shade300 : Colors.white24),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
