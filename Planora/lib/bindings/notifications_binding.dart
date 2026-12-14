import 'package:get/get.dart';
import 'package:smart_assistent/view_model/notifications_view_model.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationsViewModel>(() => NotificationsViewModel());
  }
}
