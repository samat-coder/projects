// lib/features/wizard/controllers/wizard_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/service/ad_frequency_service.dart';
import '../../app/routes/app_routes.dart';
import '../../data/service/gemini_service.dart';
import '../../data/service/ad_manager.dart';
import '../home/home_controller.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, required this.isUser, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {'text': text, 'isUser': isUser, 'timestamp': timestamp.toIso8601String()};

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
      text: json['text'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp'])
  );
}

class WizardController extends GetxController {
  final GeminiProvider _geminiProvider = GeminiProvider();

  // Step management
  final currentStep = 0.obs; // 0=business, 1=budget, 2=location, 3=plan+chat

  // Input controllers
  final businessController = TextEditingController();
  final budgetController = TextEditingController();
  final locationController = TextEditingController();

  // Selected values
  final selectedBudget = ''.obs;
  final selectedLocation = ''.obs;
  final isCustomLocation = false.obs;

  // Plan data
  final planAnswers = <String, String>{}.obs;
  final isGeneratingPlan = false.obs;

  // Report Generation
  final isGeneratingReport = false.obs;
  final generatedReport = ''.obs;

  Future<void> generateReport() async {
    if (planAnswers.isEmpty) {
      Get.snackbar('Notice', 'Please wait for questions to load first.');
      return;
    }

    isGeneratingReport.value = true;
    await _performGenerateReportAndNavigate();
  }

  Future<void> _performGenerateReportAndNavigate() async {
    try {
      final report = await _geminiProvider.generateBusinessPlanReport(
        businessType: businessController.text.trim(),
        location: locationController.text.trim(),
        budget: budgetController.text.trim(),
        answers: Map<String, String>.from(planAnswers),
      );

      // Save to local storage (HomeController handles this)
      final homeController = Get.find<HomeController>();
      await homeController.savePlan(report);

      final shouldShowAd = AdFrequencyService.instance.shouldShowOnInterval(
        'report_generate_count',
      );

      Get.snackbar(
        'Success',
        'Professional report generated and saved successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
      );

      final args = {
        'report': report,
        'businessType': businessController.text.trim(),
        'location': locationController.text.trim(),
        'budget': budgetController.text.trim(),
        'answers': Map<String, String>.from(planAnswers),
      };

      void navigateToReport() {
        Get.toNamed(Routes.REPORT_RESULT, arguments: args);
      }

      if (shouldShowAd) {
        AdManager.instance.showInterstitialAd(
          onAdClosed: navigateToReport,
        );
      } else {
        navigateToReport();
      }
    } catch (e) {
      print('Generate report error: $e');
      Get.snackbar('Error', 'Failed to generate professional report. Please try again.');
    } finally {
      isGeneratingReport.value = false;
    }
  }

  // Chat data
  final chatMessages = <ChatMessage>[].obs;
  final queryController = TextEditingController();
  final isQueryingAI = false.obs;
  final chatScrollController = ScrollController();

  static const budgetOptions = ['< ₹50,000', '₹50,000 - 1 Lac', '₹1 Lac - 2 Lac', '₹2 Lac - 5 Lac', '₹5 Lac+'];
  static const List<String> locationOptions = [
    'Ahmedabad',
    'Rajkot',
    'Surat',
    'Baroda',
    'Pune',
    'Hyderabad',
    'Chennai',
    'Bengaluru',
    'Rajasthan',
    'Delhi',
    'Kolkata',
    'Punjab',
    'Other',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args['businessType'] != null) {
        businessController.text = args['businessType'];
      }
      if (args['planName'] != null && args['planName'].toString().isNotEmpty) {
        businessController.text = args['planName'];
      }
    }
  }

  @override
  void onClose() {
    businessController.dispose();
    budgetController.dispose();
    locationController.dispose();
    queryController.dispose();
    chatScrollController.dispose();
    super.onClose();
  }

  void selectBudget(String option) {
    selectedBudget.value = option;
    budgetController.text = option;
  }

  void onBudgetChanged(String value) {
    if (!budgetOptions.contains(value)) {
      selectedBudget.value = 'Custom';
    }
  }

  void selectLocation(String city) {
    if (city == 'Other') {
      isCustomLocation.value = true;
      selectedLocation.value = '';
      locationController.clear();
    } else {
      isCustomLocation.value = false;
      selectedLocation.value = city;
      locationController.text = city;
    }
  }

  void onBackPressed() {
    if (currentStep.value > 0) {
      currentStep.value--;
    } else {
      Get.back();
    }
  }

  Future<bool> handleBackNavigation() async {
    if (currentStep.value > 0) {
      currentStep.value--;
      return false;
    }
    return true;
  }

  void submitCurrentStep() async {
    switch (currentStep.value) {
      case 0:
        if (businessController.text.trim().isEmpty) {
          Get.snackbar('Required', 'Please enter a business name',
              snackPosition: SnackPosition.BOTTOM);
          return;
        }
        currentStep.value++;
        break;

      case 1:
        String budget = budgetController.text.trim();
        if (budget.isEmpty) {
          Get.snackbar('Required', 'Please enter or select a budget',
              snackPosition: SnackPosition.BOTTOM);
          return;
        }
        currentStep.value++;
        break;

      case 2:
        if (locationController.text.trim().isEmpty) {
          Get.snackbar('Required', 'Please enter location',
              snackPosition: SnackPosition.BOTTOM);
          return;
        }
        await generateBusinessPlan();
        currentStep.value++; // Move to step 3 (review + chat)
        break;
    }
  }

  Future<void> generateBusinessPlan() async {
    if (isGeneratingPlan.value) return;

    isGeneratingPlan.value = true;
    final business = businessController.text.trim();
    final budgetVal = budgetController.text.trim();
    final location = locationController.text.trim();

    try {
      final answers = await _geminiProvider.generateBusinessPlan(
        businessType: business,
        budget: budgetVal,
        location: location,
      );
      planAnswers.assignAll(answers);

      // Add welcome message to chat
      chatMessages.clear();
      chatMessages.add(ChatMessage(
        text: '✅ Plan ready! I have created 20 specific points for your $business business. Ask me anything about costs, profits, location, or strategy.',
        isUser: false,
      ));
    } catch (e) {
      Get.snackbar('Error', 'Failed to generate plan. Using fallback.',
          snackPosition: SnackPosition.BOTTOM);
      final fallback = await _geminiProvider.generateBusinessPlan(
        businessType: business,
        budget: budgetVal,
        location: location,
      );
      planAnswers.assignAll(fallback);
    } finally {
      isGeneratingPlan.value = false;
    }
  }

  void submitQuery() async {
    final query = queryController.text.trim();
    if (query.isEmpty) return;

    // Add user message
    chatMessages.add(ChatMessage(text: query, isUser: true));
    queryController.clear();

    // Scroll to bottom
    Future.delayed(Duration(milliseconds: 100), () {
      if (chatScrollController.hasClients) {
        chatScrollController.animateTo(
          chatScrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    isQueryingAI.value = true;

    try {
      final answer = await _geminiProvider.askFollowUp(
        businessType: businessController.text.trim(),
        budget: budgetController.text.trim(),
        location: locationController.text.trim(),
        planAnswers: Map.from(planAnswers),
        userQuery: query,
      );
      chatMessages.add(ChatMessage(text: answer, isUser: false));
    } catch (e) {
      chatMessages.add(ChatMessage(
        text: 'Sorry, I am having trouble answering. Please rephrase or ask about specific numbers from the plan.',
        isUser: false,
      ));
    } finally {
      isQueryingAI.value = false;

      Future.delayed(Duration(milliseconds: 150), () {
        if (chatScrollController.hasClients) {
          chatScrollController.animateTo(
            chatScrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }
}
