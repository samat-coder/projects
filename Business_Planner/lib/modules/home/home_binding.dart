import 'package:get/get.dart';
import 'home_controller.dart';
import '../analytics/analytics_controller.dart';
import '../settings/settings_controller.dart';
import '../../modules/notifications/notifications_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeController>(HomeController());
    Get.lazyPut<AnalyticsController>(() => AnalyticsController());
    Get.lazyPut<SettingsController>(() => SettingsController());
    Get.lazyPut<MarketAlertController>(() => MarketAlertController());
  }
}
