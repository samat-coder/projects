import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../data/model/market_alert_model.dart';
import '../../data/service/market_alert_service.dart';
import '../../data/service/notification_service.dart';
import '../../data/service/storage_service.dart';

class MarketAlertController extends GetxController {
  final RxBool isEnabled = true.obs;
  final RxMap<String, bool> businessToggles = <String, bool>{}.obs;
  final RxList<MarketAlert> activeAlerts = <MarketAlert>[].obs;
  final RxMap<String, List<MarketAlert>> todaysAlerts = <String, List<MarketAlert>>{}.obs;
  final RxMap<String, bool> expandedBusinesses = <String, bool>{}.obs;
  
  final PlanStorageService _planStorage = PlanStorageService();
  final NotificationService _notificationService = NotificationService.instance;
  final MarketAlertService _alertService = MarketAlertService();

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await loadSettings();
    await checkTodaysAlerts();
    if (isEnabled.value) {
      _scheduleHourlyTask();
    }
  }

  /// Loads settings and individual business toggles from SharedPreferences.
  Future<void> loadSettings() async {
    try {
      final SharedPreferences preferences = await SharedPreferences.getInstance();
      isEnabled.value = preferences.getBool('market_alerts_master') ?? true;
      
      final String? togglesJson = preferences.getString('business_market_toggles');
      if (togglesJson != null) {
        final Map<String, dynamic> decoded = json.decode(togglesJson);
        businessToggles.assignAll(decoded.map((key, value) => MapEntry(key, value as bool)));
      }
      
      // Ensure all current businesses have a toggle (default ON if new)
      final plans = _planStorage.getAllPlans();
      for (final plan in plans) {
        if (!businessToggles.containsKey(plan.businessName)) {
          businessToggles[plan.businessName] = true;
        }
      }
    } catch (_) {}
  }

  /// Toggles the master alert switch and schedules/cancels background tasks.
  Future<void> toggle(bool value) async {
    isEnabled.value = value;
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setBool('market_alerts_master', value);
    if (value) {
      checkTodaysAlerts();
      _scheduleHourlyTask();
    } else {
      todaysAlerts.clear();
      _cancelHourlyTask();
    }
  }

  /// Toggles alert for a specific business.
  Future<void> toggleBusiness(String businessName, bool value) async {
    businessToggles[businessName] = value;
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString('business_market_toggles', json.encode(businessToggles));
    checkTodaysAlerts();
    
    if (value && isEnabled.value) {
      _showInstantAlerts(businessName);
    }
  }

  void _scheduleHourlyTask() {
    Workmanager().registerPeriodicTask(
      'market_alert_hourly',
      'fetchMarketAlerts',
      frequency: const Duration(hours: 3),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  void _cancelHourlyTask() {
    Workmanager().cancelByUniqueName('market_alert_hourly');
  }

  void _showInstantAlerts(String businessName) {
    final alerts = todaysAlerts[businessName];
    if (alerts != null) {
      for (final alert in alerts) {
        _notificationService.showInstantNotification(
          id: alert.id.hashCode,
          title: '${alert.title} - $businessName',
          body: alert.message,
        );
      }
    }
  }

  /// Checks if there's an alert for any enabled business today.
  Future<void> checkTodaysAlerts() async {
    if (!isEnabled.value) {
      todaysAlerts.clear();
      return;
    }

    final plans = _planStorage.getAllPlans();
    final enabledBusinesses = plans.where((p) => businessToggles[p.businessName] ?? true).toList();

    if (enabledBusinesses.isEmpty) {
      todaysAlerts.clear();
      return;
    }

    for (final business in enabledBusinesses) {
      // Avoid refetching if already exists for today
      if (todaysAlerts.containsKey(business.businessName)) continue;
      
      final alertsData = await _alertService.fetchThreeAlerts(business.businessName, business.location);
      if (alertsData != null && alertsData is List) {
        final List<MarketAlert> businessAlerts = [];
        for (int i = 0; i < alertsData.length; i++) {
          final item = alertsData[i];
          businessAlerts.add(MarketAlert(
            id: '${business.businessName}_${DateTime.now().hour}_$i',
            title: item['title'] ?? 'Market Alert',
            message: item['message'] ?? '',
            businessType: business.businessName,
            date: DateTime.now(),
            priority: item['priority'] ?? 'medium',
            type: item['type'] ?? 'trend',
          ));
        }
        todaysAlerts[business.businessName] = businessAlerts;
      }
    }
  }

  void dismissAlert() {
    todaysAlerts.clear();
  }
}
