import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'app/bindings/app_bindings.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'data/model/reminder_repeat_type.dart';
import 'data/service/ad_manager.dart';
import 'data/service/market_alert_service.dart';
import 'data/model/reminder_category.dart';
import 'data/model/reminder_model.dart';
import 'data/service/hive_boxes.dart';
import 'data/service/notification_service.dart';
import 'data/service/reminder_service.dart';
import 'firebase_options.dart';
import 'modules/home/widget/adopenmanager.dart';
import 'modules/home/widget/interstialappmanager.dart';
import 'modules/home/home_controller.dart';

/// Handles background Firebase messages while the app is terminated or paused.
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.instance.init();
  } catch (_) {}
}

/// Executes periodic background work for market alert notifications.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await Hive.initFlutter();
      _registerReminderAdapters();
      await _openReminderBoxes();
      await NotificationService.instance.init();
      await ReminderService.instance.restoreOnStartup();

      if (task == 'fetchMarketAlerts') {
        final MarketAlertService service = MarketAlertService();
        await service.fetchAndNotifyAll();
      }

      return Future<bool>.value(true);
    } catch (_) {
      return Future<bool>.value(false);
    }
  });
}

/// Tracks completion of core services (Firebase, Hive, SharedPreferences)
/// started in parallel with the first Flutter frame.
Future<void>? appBootstrapReady;

/// Bootstraps Firebase, notifications, and the GetX app shell.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only load what is needed before the first frame (theme & initial route).
  await Future.wait<void>(<Future<void>>[
    GetStorage.init(),
    dotenv.load(fileName: ".env"),
  ]);

  // Start core async services in the background without blocking runApp().
  final Future<void> coreBootstrap = _initCoreServices();
  appBootstrapReady = coreBootstrap;
  unawaited(_initDeferredServices(coreBootstrap));

  final box = GetStorage();
  final isDark = box.read('isDarkMode') ?? false;
  final themeIdx = box.read('themeIndex') ?? 0;
  final colors = [
    const Color(0xFF4A72FF),
    const Color(0xFF8B5CF6),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
  ];

  runApp(
    BizPlannerApp(
      appOpenAdManager: appOpenAdManager,
      isDark: isDark,
      themeIdx: themeIdx,
      colors: colors,
    ),
  );
}

/// Initializes core storage, Firebase, and Workmanager in parallel.
Future<void> _initCoreServices() async {
  await Future.wait<void>(<Future<void>>[
    SharedPreferences.getInstance().then((_) {}).catchError((_) {}),
    () async {
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
        await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
      } catch (_) {}
    }(),
    () async {
      try {
        await Hive.initFlutter();
        _registerReminderAdapters();
        await _openReminderBoxes();
      } catch (_) {}
    }(),
  ]);
}

/// Initializes permissions, reminders, and ads after the first frame renders.
Future<void> _initDeferredServices(Future<void> coreBootstrap) async {
  await coreBootstrap;
  unawaited(AdManager.instance.initialize().catchError((_) {}));
  try {
    await ReminderService.instance.restoreOnStartup();
  } catch (_) {}
  try {
    await FirebaseMessaging.instance.requestPermission();
  } catch (_) {}
}

// ─── Root App Widget with Lifecycle Observer ─────────────────────────────────
class BizPlannerApp extends StatefulWidget {
  final AppOpenAdManager appOpenAdManager;
  final bool isDark;
  final int themeIdx;
  final List<Color> colors;

  const BizPlannerApp({
    super.key,
    required this.appOpenAdManager,
    required this.isDark,
    required this.themeIdx,
    required this.colors,
  });

  @override
  State<BizPlannerApp> createState() => _BizPlannerAppState();
}

class _BizPlannerAppState extends State<BizPlannerApp>
    with WidgetsBindingObserver {

  DateTime? _backgroundTime;

  @override
  void initState() {
    super.initState();
    // Register lifecycle observer — watches background → foreground transitions
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.appOpenAdManager.dispose();
    interstitialAdManager.dispose(); // ← add this line

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    debugPrint('📱 Lifecycle: $state');

    if (state == AppLifecycleState.paused) {
      _backgroundTime ??= DateTime.now();
    }

    if (state == AppLifecycleState.resumed) {
      final backgroundTime = _backgroundTime;
      _backgroundTime = null; // Reset

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().resetSessionAdFlag();
      }

      if (interstitialAdManager.justDismissed) {
        debugPrint('Skipping App Open Ad because Interstitial was just dismissed');
        interstitialAdManager.clearDismissedFlag();
        return;
      }

      if (widget.appOpenAdManager.consumeResumeSuppression()) {
        debugPrint('Skipping App Open Ad: suppressed for external activity return');
        return;
      }

      if (backgroundTime == null) {
        debugPrint('Skipping App Open Ad: no real background pause detected');
        return;
      }

      AdManager.instance.showAppOpenAd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "BizPlanner AI",
      initialRoute: AppPages.INITIAL,
      initialBinding: AppBindings(),
      getPages: AppPages.routes,
      theme: AppTheme.createTheme(
        primaryColor: widget.colors[widget.themeIdx],
        isDarkMode: widget.isDark,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Registers Hive adapters required by the reminder feature.
void _registerReminderAdapters() {
  try {
    if (!Hive.isAdapterRegistered(31)) {
      Hive.registerAdapter(ReminderCategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(32)) {
      Hive.registerAdapter(ReminderRepeatTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(33)) {
      Hive.registerAdapter(ReminderModelAdapter());
    }
  } catch (_) {}
}

/// Opens the reminder Hive boxes before any reminder service access.
Future<void> _openReminderBoxes() async {
  try {
    if (!Hive.isBoxOpen(HiveBoxes.reminders)) {
      await Hive.openBox<ReminderModel>(HiveBoxes.reminders);
    }
    if (!Hive.isBoxOpen(HiveBoxes.reminderSettings)) {
      await Hive.openBox<dynamic>(HiveBoxes.reminderSettings);
    }
  } catch (_) {}
}
