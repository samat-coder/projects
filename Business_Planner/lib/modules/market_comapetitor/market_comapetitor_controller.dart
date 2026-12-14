import 'package:businessplanner/modules/home/home_controller.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/model/competitor_intel_model.dart';
import '../../../data/service/gemini_service.dart';
import '../../../data/model/plan_model.dart';

class RadarController extends GetxController {
  final GeminiProvider _provider = GeminiProvider();
  final _storage = GetStorage();
  
  final selectedBusiness = ''.obs;
  final intelligenceMap = <String, CompetitorIntel>{}.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  void _loadData() {
    final dynamic savedIntel = _storage.read('radar_intel_v2');
    if (savedIntel != null && savedIntel is Map) {
      savedIntel.forEach((key, value) {
        if (value is Map) {
          intelligenceMap[key.toString()] = CompetitorIntel.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
  }

  void _saveData() {
    final intelData = intelligenceMap.map((key, value) => MapEntry(key, value.toJson()));
    _storage.write('radar_intel_v2', intelData);
  }

  void selectBusiness(String businessName) {
    selectedBusiness.value = businessName;
    updateIntelligence();
  }

  void backToBusinesses() {
    selectedBusiness.value = '';
  }

  Future<void> updateIntelligence() async {
    if (selectedBusiness.isEmpty) return;
    
    isLoading.value = true;
    try {
      final homeController = Get.find<HomeController>();
      final allPlans = [...homeController.todayPlans, ...homeController.previousPlans];
      final plan = allPlans.firstWhere((p) => p.businessName == selectedBusiness.value, orElse: () => BusinessPlanReport(businessName: selectedBusiness.value, location: 'India', budget: 'Standard', sections: {}, createdAt: DateTime.now()));
      
      final intel = await _provider.getCompetitorIntelligence(
        myBusiness: plan.businessName,
        location: plan.location,
      );
      
      intelligenceMap[selectedBusiness.value] = intel;
      _saveData();
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch market intelligence');
    } finally {
      isLoading.value = false;
    }
  }
}
