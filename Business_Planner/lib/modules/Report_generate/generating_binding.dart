import 'package:get/get.dart';

import 'generating_controller.dart';

class GeneratingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GeneratingController>()) {
      Get.put<GeneratingController>(GeneratingController());
    }
  }
}
