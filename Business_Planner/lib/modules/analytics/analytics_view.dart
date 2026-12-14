import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../app/theme/responsive.dart';
import '../../app/routes/app_routes.dart';
import 'analytics_controller.dart';
import '../home/home_controller.dart';
import '../../data/model/plan_model.dart';
import '../../data/model/analytics_model.dart';
import 'widgets/revenue_chart_card.dart';
import '../../app/widget/app_loading_indicator.dart';

class AnalyticsView extends GetView<AnalyticsController> {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Obx(() {
          if (controller.selectedBusiness.value == null) return _emptyState(context);
          if (controller.isLoading.value) return _loadingState(context);
          if (controller.errorMessage.value.isNotEmpty) return _errorState(context);
          final data = controller.analytics.value;
          if (data == null) return _loadingState(context);
          return _buildDashboard(context, data);
        }),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, BusinessAnalytics data) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _sliverHeader(context),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            context.inset(),
            context.gap(8),
            context.inset(),
            context.gap(120),
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ResponsiveWrap(
                child: Column(
                  children: [
                    _kpiCards(context, data),
                    SizedBox(height: context.gap(24)),
                    const RevenueChartCard(),
                    SizedBox(height: context.gap(32)),
                    _healthScore(context, data),
                    SizedBox(height: context.gap(24)),
                    _competitorAnalysis(context, data),
                    SizedBox(height: context.gap(24)),
                    _expensePie(context, data),
                    SizedBox(height: context.gap(24)),
                    _customerAnalytics(context, data),
                    SizedBox(height: context.gap(24)),
                    _goalTracker(context, data),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────────

  Widget _sliverHeader(BuildContext context) {
    final theme = Theme.of(context);
    final homeController = Get.find<HomeController>();
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.inset(),
          context.gap(20),
          context.inset(),
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                    onTap: () => homeController.selectTab(0),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                  // 🏷 Title
                  Expanded(
                    child: Text(
                      'Business Analytics',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42), // Spacer to balance back button
                ],
              ),
            ),


            SizedBox(height: context.gap(4)),
            Text('AI-powered insights from your business plan', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15)),
            SizedBox(height: context.gap(16)),
            // Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.dividerColor),
                boxShadow: Get.isDarkMode ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedBusiness.value?.businessName,
                  isExpanded: true,
                  dropdownColor: theme.cardColor,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: theme.primaryColor),
                  items: homeController.savedPlans.map((p) => DropdownMenuItem(
                    value: p.businessName,
                    child: Text(p.businessName, style: theme.textTheme.titleLarge?.copyWith(fontSize: 16)),
                  )).toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    final plan = homeController.savedPlans.firstWhereOrNull((p) => p.businessName == val);
                    controller.selectBusiness(plan);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── KPI CARDS ──────────────────────────────────────────────────────────────

  Widget _kpiCards(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _kpi(
                'Total Revenue', 
                '₹${_fmt(data.estimatedRevenue)}', 
                'Growth Trend', 
                Icons.trending_up_rounded, 
                [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                true,
              )
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _kpi(
                'Total Profit', 
                '₹${_fmt(data.estimatedProfit)}', 
                'Net Income', 
                Icons.account_balance_wallet_rounded, 
                [const Color(0xFF10B981), const Color(0xFF059669)],
                false,
              )
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _kpi(
                'Total Expenses', 
                '₹${_fmt(data.estimatedExpenses)}', 
                'Operating Cost', 
                Icons.receipt_long_rounded, 
                [const Color(0xFFF59E0B), const Color(0xFFD97706)],
                false,
              )
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpi(String title, String value, String sub, IconData icon, List<Color> colors, bool isLarge) {
    return Container(
      padding: EdgeInsets.all(isLarge ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              if (isLarge)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ANNUAL',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
            ],
          ),
          SizedBox(height: isLarge ? 24 : 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isLarge ? 28 : 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            sub,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── HEALTH SCORE ───────────────────────────────────────────────────────────

  Widget _healthScore(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    return _card(context, 'Business Health Score', Column(
      children: [
        Stack(alignment: Alignment.center, children: [
          Container(width: 160, height: 160, decoration: BoxDecoration(shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0xFF8B5CF6).withValues(alpha: 0.15), blurRadius: 40, spreadRadius: 5)])),
          SizedBox(width: 140, height: 140,
            child: CircularProgressIndicator(value: data.healthScore / 100, strokeWidth: 14,
              backgroundColor: theme.dividerColor.withValues(alpha: 0.5),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF8B5CF6)),
              strokeCap: StrokeCap.round)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${data.healthScore}', style: theme.textTheme.headlineLarge?.copyWith(fontSize: 30)),
            Text('OUT OF 100', style: theme.textTheme.labelSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w800)),
          ]),
        ]),
        const SizedBox(height: 28),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 3.2,
          mainAxisSpacing: 16,
          children: [
            _indicator(context, 'Profitability', data.profitabilityLabel, const Color(0xFF10B981)),
            _indicator(context, 'Marketing', data.marketingLabel, theme.primaryColor),
            _indicator(context, 'Competition', data.competitionLabel, const Color(0xFFF59E0B)),
            _indicator(context, 'Customer Growth', data.growthLabel, const Color(0xFF8B5CF6)),
          ],
        ),
      ],
    ));
  }

  Widget _indicator(BuildContext context, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Row(children: [
      Container(width: 4, height: 26, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(fontSize: 10)),
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w800)),
      ]),
    ]);
  }

  // ── COMPETITOR ─────────────────────────────────────────────────────────────

  Widget _competitorAnalysis(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    final entries = data.comparison.entries.toList();
    
    return _card(context, 'Competitor Comparison', Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text('METRIC', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.5))),
                    Expanded(child: Text('YOU', textAlign: TextAlign.center, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: theme.primaryColor))),
                    Expanded(child: Text('MARKET', textAlign: TextAlign.center, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: const Color(0xFF8B5CF6)))),
                  ],
                ),
              ),
              // Table Rows
              ...List.generate(entries.length, (i) {
                final e = entries[i];
                final isLast = i == entries.length - 1;
                return _compRow(context, e.key, e.value[0], e.value[1], isLast);
              }),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (data.competitorInsight.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.05), 
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.1)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: theme.primaryColor, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    data.competitorInsight,
                    style: TextStyle(
                      fontSize: 12, 
                      color: theme.primaryColor.withValues(alpha: 0.8), 
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    )
                  )
                ),
              ],
            ),
          ),
      ],
    ));
  }

  Widget _compRow(BuildContext context, String label, double me, double comp, bool isLast) {
    final theme = Theme.of(context);
    final meVal = (me * 100).toInt();
    final compVal = (comp * 100).toInt();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2, 
            child: Text(
              label, 
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w700)
            )
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _scoreIndicator(meVal, theme.primaryColor),
                const SizedBox(width: 4),
                Text('$meVal%', style: theme.textTheme.labelSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w800, color: theme.primaryColor)),
              ],
            )
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _scoreIndicator(compVal, const Color(0xFF8B5CF6)),
                const SizedBox(width: 4),
                Text('$compVal%', style: theme.textTheme.labelSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF8B5CF6))),
              ],
            )
          ),
        ],
      ),
    );
  }

  Widget _scoreIndicator(int val, Color color) {
    IconData icon;
    if (val >= 80) icon = Icons.check_circle_rounded;
    else if (val >= 50) icon = Icons.trending_up_rounded;
    else icon = Icons.remove_circle_outline_rounded;
    
    return Icon(icon, size: 14, color: color.withValues(alpha: 0.8));
  }

  // ── EXPENSE PIE ────────────────────────────────────────────────────────────

  Widget _expensePie(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    final colors = [theme.primaryColor, const Color(0xFF10B981), const Color(0xFFF59E0B), const Color(0xFF8B5CF6), const Color(0xFFEC4899), const Color(0xFF3B82F6)];
    final entries = data.expenseBreakdown.entries.toList();
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return _card(context, 'Expense Breakdown', Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          Expanded(flex: 2, child: SizedBox(
            height: 160,
            child: PieChart(PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 32,
              sections: List.generate(entries.length, (i) => PieChartSectionData(
                value: entries[i].value,
                color: colors[i % colors.length],
                title: '',
                radius: 48,
              )),
            )),
          )),
          const SizedBox(width: 20),
          Expanded(flex: 3, child: Column(
            children: List.generate(entries.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[i % colors.length], borderRadius: BorderRadius.circular(3))),
                  ),
                  const SizedBox(width: 5),
                  Text(entries[i].key, style: theme.textTheme.titleLarge?.copyWith(overflow: TextOverflow.ellipsis,fontSize: 11, fontWeight: FontWeight.w600, color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.7))),
                ]),
                Text('${total > 0 ? ((entries[i].value / total) * 100).toInt() : 0}%',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 12, fontWeight: FontWeight.w900)),
              ]),
            )),
          )),
        ],
      ),
    ));
  }



  // ── CUSTOMER ANALYTICS ─────────────────────────────────────────────────────

  Widget _customerAnalytics(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    return _card(context, 'Customer Behavior', Column(
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _circleMetric(context, data.peakHours, 'Peak Active', theme.primaryColor),
          _circleMetric(context, data.returningPercent, 'Returning', const Color(0xFF10B981)),
          _circleMetric(context, data.ageGroup, 'Age Group', const Color(0xFF8B5CF6)),
        ]),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: theme.dividerColor)),
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Peak Order Time', style: theme.textTheme.titleLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Busiest business hours', style: theme.textTheme.labelSmall?.copyWith(fontSize: 11)),
              ]),
              Text(data.peakTime, style: theme.textTheme.titleLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w900, color: theme.primaryColor)),
            ]),
          ),
        ),
      ],
    ));
  }

  Widget _circleMetric(BuildContext context, String value, String label, Color color) {
    final theme = Theme.of(context);
    return Column(children: [
      Container(
        width: 64, height: 64,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15), textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      Text(label, style: theme.textTheme.labelSmall?.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
    ]);
  }

  // ── GOAL TRACKER ───────────────────────────────────────────────────────────

  Widget _goalTracker(BuildContext context, BusinessAnalytics data) {
    final theme = Theme.of(context);
    return _card(context, 'Business Goals Tracker', Column(
      children: data.goals.entries.map((e) {
        final amount = data.goalAmounts[e.key] ?? '';
        return Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(e.key, style: theme.textTheme.titleLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w800)),
              Text(amount, style: theme.textTheme.labelSmall?.copyWith(fontSize: 12)),
            ]),
            const SizedBox(height: 10),
            Stack(children: [
              Container(height: 10, width: double.infinity,
                  decoration: BoxDecoration(color: theme.dividerColor.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(5))),
              FractionallySizedBox(widthFactor: e.value.clamp(0.0, 1.0),
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [theme.primaryColor, const Color(0xFF8B5CF6)]),
                    borderRadius: BorderRadius.circular(5),
                    boxShadow: [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                )),
            ]),
            const SizedBox(height: 6),
            Align(alignment: Alignment.centerRight,
              child: Text('${(e.value * 100).toInt()}% complete',
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 10, fontWeight: FontWeight.w800, color: theme.primaryColor))),
          ]),
        );
      }).toList(),
    ));
  }

  // ── SHARED HELPERS ─────────────────────────────────────────────────────────

  Widget _card(BuildContext context, String title, Widget child) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.dividerColor),
        boxShadow: Get.isDarkMode ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: theme.textTheme.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: -0.4)),
        const SizedBox(height: 20),
        child,
      ]),
    );
  }

  String _fmt(double v) => v >= 100000 ? '${(v / 100000).toStringAsFixed(1)}L' : '${(v / 1000).toInt()}K';

  Widget _loadingState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const AppLoadingIndicator(size: 140),
      const SizedBox(height: 20),
      Text('Analysing your business plan...', style: theme.textTheme.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text('Groq AI is computing real metrics', style: theme.textTheme.labelSmall?.copyWith(fontSize: 15)),
    ]));
  }

  Widget _errorState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.cloud_off_rounded, size: 64, color: Color(0xFFEC4899)),
      const SizedBox(height: 16),
      Obx(() => Text(controller.errorMessage.value, style: theme.textTheme.titleLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600), textAlign: TextAlign.center)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: () => controller.selectBusiness(controller.selectedBusiness.value),
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Retry'),
        style: ElevatedButton.styleFrom(backgroundColor: theme.primaryColor, foregroundColor: Colors.white),
      ),
    ]));
  }

  Widget _emptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.analytics_rounded, size: 90, color: theme.dividerColor),
      const SizedBox(height: 20),
      Text('No Business Plans Yet', style: theme.textTheme.titleLarge?.copyWith(fontSize: 17, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      Text('Create a plan to unlock AI analytics', style: theme.textTheme.labelSmall?.copyWith(fontSize: 15)),
    ]));
  }
}
