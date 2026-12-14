import 'package:flutter/material.dart';
import 'package:smart_assistent/view/add_reminder_view.dart';
import 'package:smart_assistent/view/bottom_navbar_view.dart';
import 'package:smart_assistent/view/planner_view.dart';
import 'package:smart_assistent/view/insights_view.dart';
import 'package:smart_assistent/view/profile_view.dart';
import 'package:smart_assistent/view/ai_chat_view.dart';
import 'package:smart_assistent/bindings/reminder_binding.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/theme/responsive_layout.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view_model/theme_view_model.dart';
import 'package:smart_assistent/widgets/banner_ad_widget.dart';
import '../view_model/profile_view_model.dart';
import '../widgets/deep_work_card.dart';
import '../widgets/focus_history_list.dart';
import '../widgets/home_bottom_sheets.dart';
import '../widgets/home_header.dart';
import '../widgets/productivity_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/timeline_card.dart';
import '../widgets/upcoming_list.dart';

class HomeView extends GetView<HomeViewModel> {
  const HomeView({super.key});

  ProfileViewModel get profileController => Get.find<ProfileViewModel>();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.maxContentWidth(width);
    final themeController = Get.find<ThemeViewModel>();

    return Obx(() {
      final themeMode = themeController.themeMode.value;
      final selectedIndex = controller.selectedIndex.value;
      final pages = [
        _buildHomeTab(context),
        PlannerView(),
        InsightsView(),
        AiChatView(),
        ProfileView(),
      ];

      return Scaffold(
        key: ValueKey('home-shell-$themeMode'),
        backgroundColor: AppColors.background,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MyBannerAdWidget(),
            BottomNavbarView(
              selectedIndex: selectedIndex,
              onItemSelected: (index) {
                controller.selectedIndex.value = index;
              },
            ),
          ],
        ),
        body: Center(
          child: SizedBox(
            width: maxWidth,
            child: IndexedStack(index: selectedIndex, children: pages),
          ),
        ),
      );
    });
  }

  Widget _buildHomeTab(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.refreshHomeData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 80),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeHeader(controller: controller),
                      Obx(
                        () => profileController.aiSuggestionsEnabled.value
                            ? Column(
                                children: [
                                  const SizedBox(height: 24),
                                  RecommendationCard(controller: controller),
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 24),
                      DeepWorkCard(
                        controller: controller,
                        onSelectTask: (context) =>
                            HomeBottomSheets.showTaskSelector(
                              context,
                              controller,
                            ),
                      ),
                      const SizedBox(height: 24),
                      ProductivityCard(controller: controller),
                      const SizedBox(height: 24),
                      TimelineCard(
                        controller: controller,
                        onShowQuickActions: (context, reminder) =>
                            HomeBottomSheets.showQuickActions(
                              context,
                              reminder,
                              controller,
                            ),
                      ),
                      const SizedBox(height: 24),
                      UpcomingList(
                        controller: controller,
                        onShowQuickActions: (context, reminder) =>
                            HomeBottomSheets.showQuickActions(
                              context,
                              reminder,
                              controller,
                            ),
                      ),
                      const SizedBox(height: 24),
                      FocusHistorySection(controller: controller),
                    ],
                  ),
                  Obx(
                    () => controller.showMicTip.value
                        ? Positioned(
                            top: 52,
                            right: 0,
                            child: _MicTipBubble(
                              onDismiss: controller.dismissMicTip,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
        _floatingActionCluster(context),
      ],
    );
  }

  Widget _floatingActionCluster(BuildContext context) {
    return Positioned(
      bottom: 20,
      right: 18,
      child: FloatingActionButton(
        heroTag: 'home_fab',
        onPressed: () {
          Get.to(() => AddReminderView(), binding: ReminderBinding());
        },
        backgroundColor: AppColors.primary,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}

class _MicTipBubble extends StatelessWidget {
  const _MicTipBubble({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 68, top: 8),
          child: CustomPaint(
            size: const Size(20, 12),
            painter: _UpwardTrianglePainter(color: const Color(0xFF1F2937)),
          ),
        ),
        Container(
          width: 210,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Try AI Voice Assistant! For example:",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "• Add a meeting tomorrow at 9 AM\n• Add a task today at 5 PM",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: GestureDetector(
                  onTap: onDismiss,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "OK, Got it!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpwardTrianglePainter extends CustomPainter {
  const _UpwardTrianglePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
