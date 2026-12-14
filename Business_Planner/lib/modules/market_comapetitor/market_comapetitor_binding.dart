import 'package:businessplanner/modules/market_comapetitor/market_comapetitor_controller.dart';
import 'package:get/get.dart';

class RadarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RadarController>(() => RadarController());
  }
}
