import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:smart_assistent/bindings/app_binding.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:smart_assistent/view/splash_view.dart';
import 'package:smart_assistent/view_model/theme_view_model.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/services/notification_service.dart';
import 'package:smart_assistent/services/voice_service.dart';
import 'package:smart_assistent/services/ad_service.dart';
import 'package:smart_assistent/services/iap_service.dart';

void main() {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Route framework errors through a single handler so failures are
      // logged instead of surfacing as an unrecoverable native crash.
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        debugPrint('FlutterError: ${details.exceptionAsString()}');
      };

      // Ads are non-critical — never let an ad init failure block launch.
      try {
        final RequestConfiguration configuration = RequestConfiguration(
          testDeviceIds: <String>["DF8A88CD66560FB04694D5EC03382F2B"],
        );
        await MobileAds.instance.updateRequestConfiguration(configuration);
        MobileAds.instance.initialize();
        AdService.instance.init();
      } catch (e) {
        debugPrint('Ads init failed: $e');
      }

      ThemeMode themeMode = ThemeMode.light;

      // Storage + core services. If this fails we still launch the app
      // (with defaults) rather than showing a blank crash screen.
      try {
        await Hive.initFlutter();
        Hive.registerAdapter(ReminderAdapter());
        Hive.registerAdapter(FocusSessionAdapter());
        await Hive.openBox<Reminder>('reminders');
        await Hive.openBox<FocusSession>('focus_history');
        await Hive.openBox('ai_chat_history');

        await NotificationService().init();
        await Get.putAsync(() => VoiceService().init());
        await IapService.instance.init();

        final settingsBox = await Hive.openBox('settings');
        final bool isDarkMode = settingsBox.get(
          'darkModeEnabled',
          defaultValue: false,
        );
        themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
        Get.put(
          ThemeViewModel(initialTheme: themeMode, settingsBox: settingsBox),
        );
      } catch (e, st) {
        debugPrint('Startup init failed: $e\n$st');
      }

      runApp(SmartAssistantApp(initialTheme: themeMode));
    },
    (error, stack) {
      debugPrint('Uncaught zone error: $error\n$stack');
    },
  );
}

class SmartAssistantApp extends StatelessWidget {
  final ThemeMode initialTheme;
  const SmartAssistantApp({super.key, required this.initialTheme});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.isRegistered<ThemeViewModel>()
        ? Get.find<ThemeViewModel>()
        : Get.put(ThemeViewModel(initialTheme: initialTheme));

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Smart Assistant',
        initialBinding: AppBinding(),
        themeMode: themeController.themeMode.value,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F9FC),
          fontFamily: GoogleFonts.outfit().fontFamily,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3E2DDA),
            brightness: Brightness.light,
          ),
          cardColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF7F9FC),
            foregroundColor: Color(0xFF0F172A),
            surfaceTintColor: Colors.transparent,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF08111F),
          fontFamily: GoogleFonts.outfit().fontFamily,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF67E8F9),
            brightness: Brightness.dark,
          ),
          cardColor: const Color(0xFF111827),
          canvasColor: const Color(0xFF08111F),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF08111F),
            foregroundColor: Color(0xFFF8FAFC),
            surfaceTintColor: Colors.transparent,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xFF111827),
            surfaceTintColor: Colors.transparent,
          ),
          dividerColor: AppColors.borderLight,
        ),
        home: const SplashView(),
      ),
    );
  }
}
