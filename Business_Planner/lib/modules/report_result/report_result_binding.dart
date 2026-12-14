import 'package:get/get.dart';

import '../Report_generate/generating_controller.dart';


class ReportResultBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GeneratingController>()) {
      Get.put<GeneratingController>(GeneratingController());
    }
  }
}
