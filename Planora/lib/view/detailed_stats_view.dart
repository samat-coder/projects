import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/insights_view_model.dart';
import 'package:smart_assistent/view/task_list_view.dart';

class DetailedStatsView extends StatefulWidget {
  const DetailedStatsView({super.key});

  @override
  State<DetailedStatsView> createState() => _DetailedStatsViewState();
}

class _DetailedStatsViewState extends State<DetailedStatsView> {
  final controller = Get.find<InsightsViewModel>();
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final todayIndex = DateTime.now().weekday - 1;
    // item width (85) + separator (14) = 99
    final offset = (todayIndex * 99.0) - 24.0;
    _scrollController = ScrollController(
      initialScrollOffset: offset > 0 ? offset : 0,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainStatsCard(),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    'PRIORITY PERFORMANCE',
                    Icons.layers_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildPriorityAnalysis(),
                  const SizedBox(height: 32),
                  _buildSectionHeader('WEEKLY MOMENTUM', Icons.bolt_rounded),
                  const SizedBox(height: 16),
                  _buildEfficiencyList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.primary,
          size: 20,
        ),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'Analytics Pro',
        style: TextStyle(
          color: AppColors.darkText,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 12, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: AppColors.softText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildMainStatsCard() {
    return Obx(
      () => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.isDark
                ? [
                    const Color(0xFF1E293B),
                    const Color(0xFF0F172A),
                    const Color(0xFF1E1B4B),
                  ]
                : [const Color(0xFF6366F1), const Color(0xFFA855F7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: (AppColors.isDark ? Colors.black : const Color(0xFF6366F1))
                  .withValues(alpha: 0.25),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              Positioned(
                right: -50,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Average',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${controller.averageDailyCompletion.toStringAsFixed(1)} tasks & events',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildCircularProgress(),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: _buildStatDetail(
                              'BEST STREAK',
                              '${controller.bestStreak.value}d',
                            ),
                          ),
                          _buildDivider(),
                          Expanded(
                            child: _buildStatDetail(
                              'SCORE',
                              '${controller.productivityScore.value.toInt()}%',
                            ),
                          ),
                          _buildDivider(),
                          Expanded(child: _buildStatDetail('LEVEL', 'MASTER')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircularProgress() {
    final percent = controller.productivityScore.value / 100.0;
    return Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.deepPurpleAccent,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            '${(percent * 100).toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 24,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }

  Widget _buildStatDetail(String label, String value) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityAnalysis() {
    final dist = controller.completedPriorityDistribution;
    final total = controller.completedCount.value;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppColors.softShadow,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          _priorityBarItem(
            'High Impact',
            dist['High'] ?? 0,
            total,
            const Color(0xFFD32F2F),
            Icons.rocket_launch_rounded,
          ),
          const SizedBox(height: 24),
          _priorityBarItem(
            'Standard',
            dist['Medium'] ?? 0,
            total,
            const Color(0xFFE67E22),
            Icons.layers_rounded,
          ),
          const SizedBox(height: 24),
          _priorityBarItem(
            'Routine',
            dist['Low'] ?? 0,
            total,
            const Color(0xFF2E8B57),
            Icons.auto_awesome_motion_rounded,
          ),
        ],
      ),
    );
  }

  Widget _priorityBarItem(
    String label,
    int count,
    int total,
    Color color,
    IconData icon,
  ) {
    final percent = total == 0 ? 0.0 : count / total;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        String priorityKey = 'High';
        if (label == 'Standard') priorityKey = 'Medium';
        if (label == 'Routine') priorityKey = 'Low';

        Get.to(
          () => TaskListView(
            title: label,
            tasks: controller.getCompletedTasksByPriority(priorityKey).obs,
            themeColor: color,
            canEdit: false,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$count Items',
                style: TextStyle(
                  color: AppColors.softText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 10,
                    width: constraints.maxWidth,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.elasticOut,
                    height: 10,
                    width: constraints.maxWidth * percent,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.6)],
                      ),
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEfficiencyList() {
    final activity = controller.weeklyActivity;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return SizedBox(
      height: 140,
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: 7,
        separatorBuilder: (c, i) => const SizedBox(width: 14),
        itemBuilder: (c, i) {
          final val = activity[i];
          final isToday = DateTime.now().weekday - 1 == i;

          return GestureDetector(
            onTap: () {
              final tasksForDay = controller.getCompletedTasksForDay(i);
              Get.to(
                () => TaskListView(
                  title: '${days[i]} Items',
                  tasks: tasksForDay.obs,
                  themeColor: isToday
                      ? AppColors.primary
                      : const Color(0xFF6366F1),
                  canEdit: false,
                ),
              );
            },
            child: Container(
              width: 85,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isToday ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isToday ? AppColors.primary : AppColors.borderLight,
                  width: 1.5,
                ),
                boxShadow: isToday
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isToday) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'TODAY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                  Text(
                    days[i].toUpperCase(),
                    style: TextStyle(
                      color: isToday
                          ? Colors.white.withValues(alpha: 0.8)
                          : AppColors.softText,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    val.toInt().toString(),
                    style: TextStyle(
                      color: isToday ? Colors.white : AppColors.darkText,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isToday
                          ? Colors.white.withValues(alpha: 0.2)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'ITEMS',
                      style: TextStyle(
                        color: isToday ? Colors.white : AppColors.softText,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
