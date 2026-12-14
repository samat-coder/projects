import 'package:get/get.dart';
import 'package:smart_assistent/view_model/add_reminder_view_model.dart';

class ReminderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddReminderViewModel>(() => AddReminderViewModel());
  }
}
