import 'package:get/get.dart';

import 'create_plan_controller.dart';

class CreatePlanBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CreatePlanController>(CreatePlanController());
  }
}
