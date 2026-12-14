import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../app/routes/app_routes.dart';
import '../../data/service/ad_manager.dart';
import '../../main.dart' show appBootstrapReady;
import '../home/widget/adopenmanager.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    _navigateToNext();
  }

  void _navigateToNext() async {
    await Future.wait<void>(<Future<void>>[
      Future<void>.delayed(const Duration(seconds: 2)),
      if (appBootstrapReady != null) appBootstrapReady!,
    ]);

    final box = GetStorage();
    final hasShownOnboarding = box.read<bool>('has_shown_onboarding') ?? false;
    final nextRoute = hasShownOnboarding ? Routes.HOME : Routes.ONBOARDING;

    if (appOpenAdManager.isAdAvailable) {
      AdManager.instance.showAppOpenAd(
        onAdClosed: () {
          Get.offAllNamed(nextRoute);
        },
      );
    } else {
      Get.offAllNamed(nextRoute);
    }
  }
}
