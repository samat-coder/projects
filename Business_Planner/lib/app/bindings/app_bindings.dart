import 'package:get/get.dart';

import '../../modules/notifications/notifications_controller.dart';
import '../../modules/reminders/reminders_controller.dart';

class AppBindings extends Bindings {
  /// Registers app-wide notification feature controllers for GetX lookup.
  @override
  void dependencies() {
    Get.lazyPut<ReminderController>(
      ReminderController.new,
      fenix: true,
    );

    Get.lazyPut<MarketAlertController>(
      MarketAlertController.new,
      fenix: true,
    );
  }
}
