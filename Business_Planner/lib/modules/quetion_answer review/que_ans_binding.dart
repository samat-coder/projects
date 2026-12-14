import 'package:get/get.dart';
import 'que_ans_controller.dart';

class WizardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WizardController>(() => WizardController());
  }
}
