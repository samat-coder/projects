import 'package:get/get.dart';
import 'business_competitor_controller.dart';

class BusinessCompetitorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BusinessCompetitorController>(
      () => BusinessCompetitorController(),
    );
  }
}
