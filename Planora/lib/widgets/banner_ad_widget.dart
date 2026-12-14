import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:smart_assistent/services/iap_service.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';

class MyBannerAdWidget extends StatelessWidget {
  const MyBannerAdWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeViewModel>();
    final iapService = IapService.instance;
    
    return Obx(() {
      if (iapService.isPremium.value) {
        return const SizedBox.shrink();
      }
      if (controller.isBannerAdLoaded.value &&
          controller.homeBannerAd != null) {
        return Container(
          alignment: Alignment.center,
          width: controller.homeBannerAd!.size.width.toDouble(),
          height: controller.homeBannerAd!.size.height.toDouble(),
          child: AdWidget(ad: controller.homeBannerAd!),
        );
      }
      return const SizedBox.shrink();
    });
  }
}
