import 'package:get/get.dart';
import 'package:smart_assistent/view_model/planner_view_model.dart';

class PlannerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlannerViewModel>(() => PlannerViewModel());
  }
}
