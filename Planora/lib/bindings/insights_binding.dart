import 'package:get/get.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';

class InsightsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InsightsViewModel>(() => InsightsViewModel());
  }
}
