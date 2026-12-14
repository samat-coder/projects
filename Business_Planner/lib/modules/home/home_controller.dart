import 'package:businessplanner/data/service/ad_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/model/plan_model.dart';
import '../../data/model/savepdf_model.dart';
import '../../data/service/ad_frequency_service.dart';
import '../../data/service/reminder_service.dart';
import '../../data/service/storage_service.dart';
import '../save_pdf/widget/pdf_storage_service.dart';

class HomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var userEmail = ''.obs;
  var userName = ''.obs;
  var isLoading = false.obs;
  var selectedTabIndex = 0.obs;

  void resetSessionAdFlag() {
    // No-op under the every-3rd-visit policy
  }

  final PlanStorageService _storage = PlanStorageService();
  final PdfStorageService _pdfStorage = PdfStorageService();

  final savedPlans = <BusinessPlanReport>[].obs;
  final todayPlans = <BusinessPlanReport>[].obs;
  final previousPlans = <BusinessPlanReport>[].obs;
  final savedPdfs = <SavedPdfModel>[].obs;

  int get totalPlansCount => savedPlans.length;

  @override
  void onInit() {
    super.onInit();
    loadUser();
    loadSavedPlans();
    loadSavedPdfs();
  }

  void loadUser() {
    final user = _auth.currentUser;
    if (user != null) {
      userEmail.value = user.email ?? '';
      userName.value = user.displayName ?? '';
    }
  }

  int get todayPlansCount {
    final now = DateTime.now();
    return savedPlans.where((plan) {
      final date = plan.createdAt;
      return date.year == now.year && date.month == now.month && date.day == now.day;
    }).length;
  }

  // Plans created Yesterday
  int get yesterdayPlansCount {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return savedPlans.where((plan) {
      final date = plan.createdAt;
      return date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day;
    }).length;
  }


  Future<void> addPdf(BusinessPlanReport report, String filePath) async {
    final pdf = SavedPdfModel(
      name: report.businessName,
      path: filePath,
      createdAt: DateTime.now(),
    );
    await _pdfStorage.savePdf(pdf);
    await loadSavedPdfs();
  }

  Future<void> loadSavedPdfs() async {
    final all = await _pdfStorage.getAllPdfs();
    savedPdfs.assignAll(all);
  }

  Future<void> deletePdf(String path) async {
    await _pdfStorage.deletePdf(path);
    await loadSavedPdfs();
    Get.snackbar(
      'Deleted',
      'PDF has been removed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme?.cardColor,
      colorText: Get.theme?.primaryColor,
    );
  }

  String get greetingName {
    if (userName.value.trim().isNotEmpty) {
      return userName.value.trim().split(' ').first;
    }

    if (userEmail.value.trim().isNotEmpty) {
      return userEmail.value.trim().split('@').first;
    }

    return 'Meet';
  }

  void selectTab(int index) {
    if (index == 1) {
      final shouldShowAd = AdFrequencyService.instance.shouldShowOnInterval(
        'my_plans_visit_count',
      );

      if (shouldShowAd) {
        AdManager.instance.showInterstitialAd();
      }
    }
    selectedTabIndex.value = index;
  }

  void loadSavedPlans() {
    final allPlans = _storage.getAllPlans();
    savedPlans.assignAll(allPlans);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    todayPlans.assignAll(allPlans.where((p) {
      final pDate = DateTime(p.createdAt.year, p.createdAt.month, p.createdAt.day);
      return pDate.isAtSameMomentAs(today);
    }).toList());

    previousPlans.assignAll(allPlans.where((p) {
      final pDate = DateTime(p.createdAt.year, p.createdAt.month, p.createdAt.day);
      return pDate.isBefore(today);
    }).toList());
  }

  void openPlan(BusinessPlanReport report) {
    Get.toNamed(Routes.REPORT_RESULT, arguments: {
      'report': report,
      'businessType': report.businessName,
    });
  }

  Future<void> savePlan(BusinessPlanReport report) async {
    await _storage.savePlan(report);
    await ReminderService.instance.syncFromReport(report);
    loadSavedPlans();
  }

  Future<void> deletePlan(String businessName) async {
    await _storage.deletePlan(businessName);
    loadSavedPlans();
    Get.snackbar(
      'Deleted',
      '$businessName has been removed.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme?.cardColor,
      colorText: Get.theme?.primaryColor,
    );
  }

  void openCreatePlan() {
    Get.toNamed(Routes.CREATE_PLAN);
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _auth.signOut();
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      Get.snackbar('Error', 'Failed to logout. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
