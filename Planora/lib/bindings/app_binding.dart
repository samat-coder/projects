import 'package:get/get.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';
import 'package:smart_assistent/view_model/notifications_view_model.dart';
import 'package:smart_assistent/view_model/onboarding_view_model.dart';
import 'package:smart_assistent/view_model/planner_view_model.dart';
import 'package:smart_assistent/view_model/profile_view_model.dart';
import 'package:smart_assistent/view_model/splash.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SplashViewModel>(SplashViewModel());
    Get.lazyPut<OnboardingViewModel>(() => OnboardingViewModel());
    Get.lazyPut<HomeViewModel>(() => HomeViewModel());
    Get.lazyPut<PlannerViewModel>(() => PlannerViewModel());
    Get.lazyPut<InsightsViewModel>(() => InsightsViewModel());
    Get.lazyPut<AiChatViewModel>(() => AiChatViewModel());
    Get.put<ProfileViewModel>(ProfileViewModel());
    Get.lazyPut<NotificationsViewModel>(() => NotificationsViewModel());
  }
}
