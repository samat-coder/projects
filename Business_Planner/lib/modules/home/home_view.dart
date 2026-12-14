import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import 'home_controller.dart';
import 'widget/hero_banner_carousel.dart';
import 'widget/page_indicator.dart';
import 'widget/section_title.dart';
import 'widget/quick_tools_grid.dart';
import 'widget/activity_row.dart';
import 'widget/recent_plans.dart';
import 'widget/home_bottom_nav_bar.dart';
import 'widget/blur_orb.dart';
import '../analytics/analytics_view.dart';
import '../settings/settings_view.dart';
import '../../modules/notifications/notifications_controller.dart';
import 'widget/banner_ad_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Obx(() {
      final currentIndex = controller.selectedTabIndex.value;

      return WillPopScope(
        onWillPop: () async {
          if (currentIndex != 0) {
            controller.selectTab(0);
            return false;
          }
          return true;
        },
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          bottomNavigationBar: SafeArea(
            child: HomeBottomNavBar(
              currentIndex: currentIndex,
              onSelect: controller.selectTab,
              onCenterTap: controller.openCreatePlan,
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: Builder(
              builder: (_) {
                if (currentIndex == 0) return _buildHomeContent(context);
                if (currentIndex == 1) return _buildPlansContent(context);
                if (currentIndex == 2) return const AnalyticsView();
                if (currentIndex == 3) return const SettingsView();

                return Center(child: Text('Tab $currentIndex Coming Soon'));
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHomeContent(BuildContext context) {
    final theme = Theme.of(context);
    final inset = context.inset();
    final sectionGap = context.gap(24);
    final itemGap = context.gap(14);
    return Stack(
      children: [
        // Background Decorative Orbs
        Positioned(
          top: -context.hp(0.14),
          right: -context.wp(0.16),
          child: BlurOrb(
            size: context.scale(240, min: 0.85, max: 1.4),
            colors: [theme.primaryColor.withValues(alpha: 0.2), theme.primaryColor.withValues(alpha: 0)],
          ),
        ),
        Positioned(
          top: context.hp(0.24),
          left: -context.wp(0.2),
          child: BlurOrb(
            size: context.scale(220, min: 0.85, max: 1.35),
            colors: [const Color(0xFFA48BFF).withValues(alpha: 0.1), const Color(0xFFA48BFF).withValues(alpha: 0)],
          ),
        ),

        // Main Content
        Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(inset, context.gap(20), inset, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🧊 AppBar Style Container
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.gap(10),
                      vertical: context.gap(10),
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: theme.dividerColor),
                      boxShadow: Get.isDarkMode ? [] : [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(context.radius(10)),
                          ),
                          child: Icon(
                            Icons.dashboard_rounded,
                            size: 18,
                            color: theme.primaryColor,
                          ),
                        ),
                        SizedBox(width: context.gap(16)),
                        // 🏷 Title
                        Expanded(
                          child: Text(
                            'Home Page',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: context.scale(19),
                              fontWeight: FontWeight.w800,
                              color: theme.primaryColor,
                            ),
                          ),
                        ),
                        SizedBox(width: context.gap(34)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(inset, context.gap(20), inset, context.gap(20)),
                child: ResponsiveWrap(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HeroBannerCarousel(),
                      SizedBox(height: sectionGap),
                      SectionTitle(title: 'Quick Tools', onTap: () {}),
                      SizedBox(height: itemGap),
                      const QuickToolsGrid(),
                      SizedBox(height: sectionGap),
                      SectionTitle(title: 'Your Activity', onTap: () {}),
                      SizedBox(height: itemGap),
                      const ActivityRow(),
                      SizedBox(height: sectionGap),
                      SectionTitle(
                        title: "Today's Plans",
                        onTap: () => controller.selectTab(1),
                      ),
                      SizedBox(height: itemGap),
                      RecentPlans(items: controller.todayPlans),
                    ],
                  ),
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ],
    );
  }

  Widget _buildPlansContent(BuildContext context) {
    final theme = Theme.of(context);
    final inset = context.inset();
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(inset, context.gap(20), inset, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🧊 AppBar Style Container
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: context.gap(10),
                  vertical: context.gap(10),
                ),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.dividerColor),
                  boxShadow: Get.isDarkMode ? [] : [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8)),
                  ],
                ),
                child: Row(
                  children: [
                    // 🔙 Back Button
                    GestureDetector(
                      onTap: () => controller.selectTab(0),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(context.radius(10)),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: context.gap(16)),
                    // 🏷 Title
                    Expanded(
                      child: Text(
                        'My Plans',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.scale(19),
                          fontWeight: FontWeight.w800,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: context.gap(34)),
                  ],
                ),
              ),

              SizedBox(height: context.gap(20)),

              // 📊 Subtitle
              Obx(
                () => Text(
                  'You have ${controller.savedPlans.length} active business plans',
                  style: theme.textTheme.bodyMedium,
                ),
              ),

              SizedBox(height: context.gap(16)),
            ],
          ),
        ),

        // 📂 Plans List
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(inset, 0, inset, context.gap(120)),
            child: ResponsiveWrap(
              child: Obx(() {
                if (controller.savedPlans.isEmpty) {
                  return const RecentPlans();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.todayPlans.isNotEmpty) ...[
                      const SectionTitle(title: 'Today'),
                      SizedBox(height: context.gap(12)),
                      RecentPlans(items: controller.todayPlans),
                      SizedBox(height: context.gap(24)),
                    ],
                    if (controller.previousPlans.isNotEmpty) ...[
                      const SectionTitle(title: 'Previous Plans'),
                      SizedBox(height: context.gap(12)),
                      RecentPlans(items: controller.previousPlans),
                    ],
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
