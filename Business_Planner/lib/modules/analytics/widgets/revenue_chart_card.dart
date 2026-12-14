import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../analytics_controller.dart';

/// MODERN MOBILE BUSINESS ANALYTICS CHART
/// Features: Smooth curves, Glow effects, Interactive tooltips, Premium Legends
class RevenueChartCard extends GetView<AnalyticsController> {
  const RevenueChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Get.isDarkMode;

    return Obx(() {
      final pts = controller.chartData;
      if (pts.isEmpty) return const SizedBox.shrink();

      final maxVal = pts
          .map((p) => [p.revenue, p.expenses, p.profit])
          .expand((l) => l)
          .reduce((a, b) => a > b ? a : b);

      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 30,
              offset: const Offset(0, 15),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Financial Growth',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Jan – Dec Performance',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 15,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.auto_graph_rounded, color: theme.primaryColor, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // CHART AREA
            AspectRatio(
              aspectRatio: 1.5,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxVal * 1.2,
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchTooltipData: LineTouchTooltipData(
                      tooltipBgColor: isDark ? const Color(0xFF1F2937) : Colors.white,
                      tooltipRoundedRadius: 12,
                      tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      tooltipBorder: BorderSide(color: theme.dividerColor, width: 1),
                      getTooltipItems: (spots) => spots.map((s) {
                        final labels = ['Revenue', 'Profit', 'Expenses'];
                        final colors = [const Color(0xFF6366F1), const Color(0xFF10B981), const Color(0xFFF59E0B)];
                        return LineTooltipItem(
                          '${labels[s.barIndex]}\n',
                          TextStyle(
                            color: colors[s.barIndex],
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          children: [
                            TextSpan(
                              text: '₹${_fmtLarge(s.y)}',
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                      return spotIndexes.map((index) {
                        return TouchedSpotIndicatorData(
                          FlLine(color: barData.color?.withValues(alpha: 0.3), strokeWidth: 4),
                          FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                              radius: 6,
                              color: Colors.white,
                              strokeWidth: 3,
                              strokeColor: barData.color ?? Colors.transparent,
                            ),
                          ),
                        );
                      }).toList();
                    },
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxVal / 4,
                    getDrawingHorizontalLine: (v) => FlLine(
                      color: theme.dividerColor.withValues(alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          if (i < 0 || i >= pts.length || i % 2 != 0) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              pts[i].month,
                              style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 46,
                        getTitlesWidget: (v, meta) {
                          if (v == 0) return const SizedBox.shrink();
                          return Text(
                            '₹${_fmtTitle(v)}',
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.4),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    // REVENUE - INDIGO
                    _lineBar(
                      pts.map((p) => p.revenue).toList(),
                      const Color(0xFF6366F1),
                      [const Color(0xFF6366F1).withValues(alpha: 0.2), const Color(0xFF6366F1).withValues(alpha: 0.0)],
                    ),
                    // PROFIT - EMERALD
                    _lineBar(
                      pts.map((p) => p.profit).toList(),
                      const Color(0xFF10B981),
                      [const Color(0xFF10B981).withValues(alpha: 0.15), const Color(0xFF10B981).withValues(alpha: 0.0)],
                    ),
                    // EXPENSES - AMBER
                    _lineBar(
                      pts.map((p) => p.expenses).toList(),
                      const Color(0xFFF59E0B),
                      [const Color(0xFFF59E0B).withValues(alpha: 0.1), const Color(0xFFF59E0B).withValues(alpha: 0.0)],
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOutCubic,
              ),
            ),

            const SizedBox(height: 24),
            
            // LEGEND
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _legendItem('Revenue', const Color(0xFF6366F1)),
                  _legendItem('Profit', const Color(0xFF10B981)),
                  _legendItem('Expenses', const Color(0xFFF59E0B)),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  LineChartBarData _lineBar(List<double> values, Color color, List<Color> gradientColors) {
    return LineChartBarData(
      spots: List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i])),
      isCurved: true,
      curveSmoothness: 0.35,
      color: color,
      barWidth: 4,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      shadow: Shadow(
        color: color.withValues(alpha: 0.3),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4, spreadRadius: 1)
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  String _fmtTitle(double v) {
    if (v >= 10000000) return '${(v / 10000000).toStringAsFixed(1)}Cr';
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toInt()}k';
    return v.toInt().toString();
  }

  String _fmtLarge(double v) {
     return v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
