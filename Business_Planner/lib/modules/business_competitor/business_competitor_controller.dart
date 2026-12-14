import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/service/gemini_service.dart';
import '../../data/service/storage_service.dart';
import '../../data/model/plan_model.dart';
import '../../data/model/business_comparison_model.dart';

class BusinessCompetitorController extends GetxController {
  final GeminiProvider _geminiProvider = GeminiProvider();
  final PlanStorageService _storage = PlanStorageService();

  final business1Controller = TextEditingController();
  final business2Controller = TextEditingController();
  final locationController = TextEditingController();

  var isLoading = false.obs;
  var comparisonResult = Rxn<BusinessComparisonModel>();
  var savedPlans = <BusinessPlanReport>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadSavedPlans();

    // Clear result when inputs change
    business1Controller.addListener(_onInputChange);
    business2Controller.addListener(_onInputChange);
    locationController.addListener(_onInputChange);
  }

  void _onInputChange() {
    if (comparisonResult.value != null) {
      comparisonResult.value = null;
    }
  }

  void loadSavedPlans() {
    savedPlans.assignAll(_storage.getAllPlans());
  }

  void selectSavedPlan1(BusinessPlanReport plan) {
    business1Controller.text = plan.businessName;
  }

  void selectSavedPlan2(BusinessPlanReport plan) {
    business2Controller.text = plan.businessName;
  }

  Future<void> compare() async {
    final b1 = business1Controller.text.trim();
    final b2 = business2Controller.text.trim();
    final loc = locationController.text.trim();

    if (b1.isEmpty || b2.isEmpty || loc.isEmpty) {
      Get.snackbar('Input Required', 'Please enter both business names and location.');
      return;
    }

    isLoading.value = true;
    comparisonResult.value = null;

    try {
      final result = await _geminiProvider.compareBusinesses(
        business1: b1,
        business2: b2,
        location: loc,
      );

      if (result != null) {
        comparisonResult.value = result;
      } else {
        Get.snackbar('Error', 'Failed to generate comparison. Please try again.');
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    business1Controller.dispose();
    business2Controller.dispose();
    locationController.dispose();
    super.onClose();
  }
}
