import 'package:businessplanner/modules/market_comapetitor/market_comapetitor_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/responsive.dart';
import '../../app/widget/screen_top_bar.dart';
import '../home/home_controller.dart';
import '../../app/widget/app_loading_indicator.dart';

class RadarView extends GetView<RadarController> {
  const RadarView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Obx(() => Padding(
              padding: EdgeInsets.fromLTRB(
                context.inset(),
                context.gap(10),
                context.inset(),
                0,
              ),
              child: ScreenTopBar(
                title: controller.selectedBusiness.isEmpty ? 'Select Business' : 'Market Competitor',
                onBack: () {
                  if (controller.selectedBusiness.isEmpty) {
                    Get.back();
                  } else {
                    controller.backToBusinesses();
                  }
                },
              ),
            )),
            Expanded(
              child: Obx(() {
                if (controller.selectedBusiness.isEmpty) {
                  return _buildBusinessSelector(context);
                }
                return _buildIntelligenceFeed(context);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessSelector(BuildContext context) {
    final theme = Theme.of(context);
    final homeController = Get.find<HomeController>();
    final allPlans = [...homeController.todayPlans, ...homeController.previousPlans];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.inset(),
            context.gap(10),
            context.inset(),
            context.gap(20),
          ),
          child: Text(
            'Choose a business to scan its\nmarket competitors & threats',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
          ),
        ),
        Expanded(
          child: allPlans.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.radar_rounded, size: 64, color: theme.dividerColor),
                      const SizedBox(height: 16),
                      Text('No business plans found', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: context.inset()),
                  itemCount: allPlans.length,
                  itemBuilder: (context, index) {
                    final plan = allPlans[index];
                    return GestureDetector(
                      onTap: () => controller.selectBusiness(plan.businessName),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.dividerColor),
                          boxShadow: theme.brightness == Brightness.light ? const [
                            BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                          ] : [],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                              child: Icon(Icons.radar_rounded, color: theme.primaryColor, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.businessName,
                                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Scan market in ${plan.location}',
                                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.dividerColor),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildIntelligenceFeed(BuildContext context) {
    final intel = controller.intelligenceMap[controller.selectedBusiness.value];
    final loading = controller.isLoading.value;

    if (loading) {
      final theme = Theme.of(context);
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLoadingIndicator(size: 140),
            const SizedBox(height: 24),
            Text('Scanning Market Landscape...', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Analyzing competitors & local threats', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13)),
          ],
        ),
      );
    }

    if (intel == null) {
      final theme = Theme.of(context);
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: context.inset()),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.sensors_off_rounded,
                  size: 32,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Market Intelligence Offline',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'The scanning model might be busy or unavailable right now. Please try again to retrieve your analysis.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  height: 1.5,
                  color: theme.textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: controller.updateIntelligence,
                icon: const Icon(Icons.refresh_rounded, size: 20, color: Colors.white),
                label: const Text(
                  'Retry Scanning',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(context.inset()),
      child: ResponsiveWrap(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCompetitorSection(context, intel.topCompetitors),
            SizedBox(height: context.gap(24)),
            _buildBulletSection(context, ' 5 Key Points to Win', intel.winningPoints, color: const Color(0xFF4A72FF)),
            SizedBox(height: context.gap(24)),
            _buildBulletSection(context,' Must-Have Features', intel.mustHaveFeatures, color: const Color(0xFF2CBC73)),
            SizedBox(height: context.gap(24)),
            _buildHighlightBox(context,' Your Unfair Advantage', intel.unfairAdvantage, color: const Color(0xFF8B5CFF)),
            SizedBox(height: context.gap(24)),
            _buildHighlightBox(context,' Biggest Risk', intel.biggestRisk, color: Colors.redAccent, isWarning: true),
            SizedBox(height: context.gap(40)),
          ],
        ),
      ),
    );
  }

  Widget _buildCompetitorSection(BuildContext context, List<Map<String, String>> competitors) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ' Top 5 Real Competitors',
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: List.generate(competitors.length, (index) {
              final c = competitors[index];
              final isLast = index == competitors.length - 1;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: isLast ? null : Border(bottom: BorderSide(color: theme.dividerColor)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: _getThreatColor(c['threat'] ?? '').withValues(alpha: 0.1),
                      child: Text(
                        (index + 1).toString(),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _getThreatColor(c['threat'] ?? '')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                c['name'] ?? 'Unknown',
                                style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              const Spacer(),
                              _buildThreatBadge(c['threat'] ?? 'Low'),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c['why'] ?? '',
                            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBulletSection(BuildContext context,String title, List<String> items, {required Color color}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.1)),
            boxShadow: theme.brightness == Brightness.light ? [
              BoxShadow(color: color.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ] : [],
          ),
          child: Column(
            children: items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, size: 18, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightBox(BuildContext context, String title, String content, {required Color color, bool isWarning = false}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isWarning ? theme.colorScheme.errorContainer : color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Text(
            content,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: isWarning ? theme.colorScheme.onErrorContainer : color.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThreatBadge(String threat) {
    final color = _getThreatColor(threat);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        threat.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }

  Color _getThreatColor(String threat) {
    switch (threat.toLowerCase()) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      case 'low': return Colors.green;
      default: return Colors.grey;
    }
  }
}
