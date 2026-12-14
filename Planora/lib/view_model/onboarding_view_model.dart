import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/view/profile_setup_view.dart';

class OnboardingViewModel extends GetxController {
  final pageController = PageController();
  final currentPage = 0.obs;

  final List<OnboardingData> pages = [
    OnboardingData(
      title: 'AI Assistant',
      description:
          'Your personal companion for a productive life. Let AI handle the complexity.',
      image: 'assets/onboarding/onboarding_ai.png',
      color: const Color(0xFF6366F1),
    ),
    OnboardingData(
      title: 'Smart Scheduling',
      description:
          'Visualize your day with a beautiful timeline. Never miss what matters.',
      image: 'assets/onboarding/onboarding_planner.png',
      color: const Color(0xFF06B6D4),
    ),
    OnboardingData(
      title: 'Deep Work Mastery',
      description:
          'Block distractions and enter the flow state with dedicated focus sessions.',
      image: 'assets/onboarding/onboarding_focus.png',
      color: const Color(0xFF8B5CF6),
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() {
    if (currentPage.value < pages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      finish();
    }
  }

  void finish() {
    Get.to(
      () => const ProfileSetupView(),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 400),
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final String image;
  final Color color;

  OnboardingData({
    required this.title,
    required this.description,
    required this.image,
    required this.color,
  });
}
