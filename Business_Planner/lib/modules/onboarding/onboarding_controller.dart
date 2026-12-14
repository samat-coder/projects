import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../app/routes/app_routes.dart';

class OnboardingController extends GetxController {
  final pageController = PageController();
  var currentPage = 0.obs;
  Timer? _timer;

  final List<OnboardingItem> items = [
    OnboardingItem(
      title: '📊 Market Analysis',
      description:
          'Understand your target customers, demand, and local trends. Identify opportunities, pricing range, and customer behavior to position your business effectively.',
      image: 'assets/images/market.png',
      nextLabel: 'Continue',
      skipLabel: 'Skip Analysis',
    ),
    OnboardingItem(
      title: '🏭 Industry Analysis',
      description:
          'Get insights into industry growth, competition, and market standards. Analyze key players, risks, and trends to build a strong strategic foundation.',
      image: 'assets/images/industry.png',
      nextLabel: 'Next Step',
      skipLabel: 'Skip Industry',
    ),
    OnboardingItem(
      title: '💰 Financial Plan',
      description:
          'Estimate startup costs, revenue, and profit projections. Plan expenses, pricing, and break-even to ensure long-term sustainability.',
      image: 'assets/images/finance.png',
      nextLabel: 'Let\'s Start',
      skipLabel: 'Skip Finance',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (currentPage.value < items.length - 1) {
        next();
      } else {
        // Optional: loop back to start or just stop
        // pageController.animateToPage(0, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
        _timer?.cancel();
      }
    });
  }

  void onPageChanged(int index) {
    currentPage.value = index;
    _startTimer(); // Reset timer on manual swipe
  }

  void next() {
    if (currentPage.value < items.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    } else {
      finish();
    }
  }

  void skip() {
    finish();
  }

  void finish() {
    _timer?.cancel();
    GetStorage().write('has_shown_onboarding', true);
    Get.offAllNamed(Routes.HOME);
  }

  @override
  void onClose() {
    _timer?.cancel();
    pageController.dispose();
    super.onClose();
  }
}

class OnboardingItem {
  final String title;
  final String description;
  final String image;
  final String? nextLabel;
  final String? skipLabel;

  OnboardingItem({
    required this.title,
    required this.description,
    required this.image,
    this.nextLabel,
    this.skipLabel,
  });
}
