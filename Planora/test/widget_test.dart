import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:smart_assistent/model/focus_session_model.dart';
import 'package:smart_assistent/services/iap_service.dart';
import 'package:smart_assistent/services/voice_service.dart';
import 'package:smart_assistent/view/home_view.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/profile_view_model.dart';
import 'package:smart_assistent/view_model/planner_view_model.dart';
import 'package:smart_assistent/view_model/theme_view_model.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';
import 'package:smart_assistent/view_model/ai_chat_view_model.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    // Isolated Hive environment for testing
    tempDir = await Directory.systemTemp.createTemp('planora_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ReminderAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(FocusSessionAdapter());
    
    await Hive.openBox<Reminder>('reminders');
    await Hive.openBox<FocusSession>('focus_history');
    await Hive.openBox('ai_chat_history');
    final settingsBox = await Hive.openBox('settings');
    await settingsBox.put('onboarding_completed', true);
    await settingsBox.put('username', 'Alex');

    // Register ViewModels & Services
    Get.put(ThemeViewModel(initialTheme: ThemeMode.light, settingsBox: settingsBox));
    Get.put(VoiceService());
    Get.put(HomeViewModel());
    Get.put(PlannerViewModel());
    Get.put(ProfileViewModel());
    Get.put(InsightsViewModel());
    Get.put(AiChatViewModel());
    
    // Init Mock IAP
    await IapService.instance.init();
  });

  tearDown(() async {
    Get.reset();
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  testWidgets('dashboard renders and navbar switches screens', (
    WidgetTester tester,
  ) async {
    // Set screen size
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 600),
          disableAnimations: true,
        ),
        child: GetMaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: HomeView(),
            ),
          ),
        ),
      ),
    );

    // Pump initial frames to load views
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Dashboard texts
    expect(find.text('Hello, Alex!'), findsOneWidget);
    expect(find.text('Deep Work'), findsOneWidget);
    expect(find.text("TODAY'S TIMELINE"), findsOneWidget);

    // Switch to Planner screen
    await tester.tap(find.text('Planner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify Planner text
    expect(find.text('No reminders found'), findsOneWidget);

    // Cancel HomeViewModel timer before ending
    final homeVM = Get.find<HomeViewModel>();
    homeVM.onClose();

    // Pump to flush remaining animations
    await tester.pump(const Duration(seconds: 1));
  });
}
