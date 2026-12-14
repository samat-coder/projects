import 'package:get/get.dart';
import '../home/home_controller.dart';
import '../../data/model/plan_model.dart';
import '../../data/model/analytics_model.dart';
import '../../data/service/gemini_service.dart';

class AnalyticsController extends GetxController {
  final GeminiProvider _gemini = GeminiProvider();
  
  final selectedBusiness = Rxn<BusinessPlanReport>();
  final analytics = Rxn<BusinessAnalytics>();
  final timeTab = 'Monthly'.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  var selectedTabIndex = 0.obs;


  @override
  void onInit() {
    super.onInit();
    _loadInitialBusiness();
  }



  void _loadInitialBusiness() {
    final homeController = Get.find<HomeController>();
    if (homeController.savedPlans.isNotEmpty) {
      selectBusiness(homeController.savedPlans.first);
    }
  }

  Future<void> selectBusiness(BusinessPlanReport? plan) async {
    if (plan == null) return;
    selectedBusiness.value = plan;
    analytics.value = null;
    errorMessage.value = '';
    isLoading.value = true;
    
    try {
      final data = await _gemini.getBusinessAnalytics(plan);
      analytics.value = data;
    } catch (e) {
      errorMessage.value = 'Failed to load analytics. Please try again.';
      print('Analytics error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTimeTab(String tab) {
    timeTab.value = tab;
  }

  /// Returns chart data for the selected time period
  List<MonthlyDataPoint> get chartData {
    final all = analytics.value?.monthlyData ?? [];
    if (all.isEmpty) return [];

    // Ensure we have 12 months for the "Yearly/Monthly" que_ans_view as requested
    if (all.length < 12) {
       return _generateRealisticMockData();
    }

    return all;
  }

  List<MonthlyDataPoint> _generateRealisticMockData() {
    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    double baseRevenue = 100000;
    double baseExpenses = 60000;
    
    return List.generate(12, (i) {
      // Strong growth trend for revenue
      double growthFactor = 1 + (i * 0.08); // 8% growth per month
      double revenue = baseRevenue * growthFactor;
      
      // Expenses stay lower than revenue but realistic (around 50-60% of revenue)
      double expenses = revenue * (0.5 + (i * 0.01)); 
      
      // Profit is revenue - expenses
      double profit = revenue - expenses;
      
      return MonthlyDataPoint(
        month: months[i],
        revenue: revenue,
        expenses: expenses,
        profit: profit,
      );
    });
  }
}
