import 'package:get/get.dart';
import '../../modules/Report_generate/generating_binding.dart';
import '../../modules/Report_generate/generating_view.dart';
import '../../modules/market_comapetitor/market_comapetitor_view.dart';
import '../../modules/quetion_answer review/que_ans_binding.dart';
import '../../modules/quetion_answer review/que_ans_view/que_view.dart';
import '../../modules/splash/splash_view.dart';
import '../../modules/create_plan/create_plan_binding.dart';
import '../../modules/create_plan/create_plan_view.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/home_view.dart';
import '../../modules/onboarding/onboarding_binding.dart';
import '../../modules/onboarding/onboarding_view.dart';

import '../../modules/report_result/report_result_binding.dart';
import '../../modules/report_result/report_result_view.dart';
import '../../modules/splash/splash_binding.dart';
import '../../modules/market_comapetitor//market_comapetitor_binding.dart';
import '../../modules/business_competitor/business_competitor_binding.dart';
import '../../modules/business_competitor/business_competitor_view.dart';
import '../../modules/analytics/analytics_view.dart';
import '../../modules/analytics/analytics_binding.dart';
import '../../modules/settings/settings_view.dart';
import '../../modules/settings/settings_binding.dart';
import '../../modules/notifications/notifications_view.dart';
import '../../modules/notifications/notifications_binding.dart';
import '../../modules/reminders/reminders_view.dart';
import '../../modules/reminders/reminders_binding.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Paths.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Paths.CREATE_PLAN,
      page: () => const CreatePlanView(),
      binding: CreatePlanBinding(),
    ),
    GetPage(
      name: Paths.WIZARD,
      page: () => const WizardView(),
      binding: WizardBinding(),
    ),
    GetPage(
      name: Paths.GENERATING,
      page: () => const GeneratingView(),
      binding: GeneratingBinding(),
    ),
    GetPage(
      name: Paths.REPORT_RESULT,
      page: () =>  ReportResultView(),
      binding: ReportResultBinding(),
    ),

    GetPage(
      name: Routes.RADAR,
      page: () => const RadarView(),
      binding: RadarBinding(),
    ),
    GetPage(
      name: Routes.BUSINESS_COMPETITOR,
      page: () => const BusinessCompetitorView(),
      binding: BusinessCompetitorBinding(),
    ),
    GetPage(
      name: Routes.ANALYTICS,
      page: () => const AnalyticsView(),
      binding: AnalyticsBinding(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: Routes.NOTIFICATIONS,
      page: () => NotificationsView(
        section: (Get.arguments as NotificationsSection?) ?? NotificationsSection.marketAlerts,
      ),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: Routes.REMINDERS,
      page: () => const RemindersView(),
      binding: RemindersBinding(),
    ),

  ];
}
