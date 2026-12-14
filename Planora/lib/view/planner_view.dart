import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/view/event_details_view.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/widgets/premium_card.dart';
import 'package:smart_assistent/view_model/planner_view_model.dart';
import 'package:smart_assistent/model/reminder_model.dart';
import 'package:intl/intl.dart';
import 'package:smart_assistent/view/add_reminder_view.dart';
import 'package:smart_assistent/bindings/reminder_binding.dart';
import 'package:google_fonts/google_fonts.dart';

import '../view_model/profile_view_model.dart';

class PlannerView extends GetView<PlannerViewModel> {
  const PlannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(
          () => controller.isSelectionMode.value
              ? _buildSelectionAppBar()
              : _buildAppBar(),
        ),
      ),
      body: Obx(
        () => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: controller.isCalendarView.value
              ? _buildCalendarLayout(context)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilters(),
                    SizedBox(height: 20),
                    Obx(
                      () =>
                          Get.find<ProfileViewModel>()
                              .aiSuggestionsEnabled
                              .value
                          ? Column(
                              children: [
                                GestureDetector(
                                  onTap: controller.isOptimizing.value
                                      ? null
                                      : () => controller.optimizeSchedule(),
                                  child: _buildOptimizeChip(
                                    controller.isOptimizing.value,
                                  ),
                                ),
                                SizedBox(height: 32),
                              ],
                            )
                          : SizedBox.shrink(),
                    ),

                    // Today Section
                    if (controller.todayReminders.isNotEmpty) ...[
                      _buildSectionHeader(
                        'Today',
                        badgeText: DateFormat(
                          'MMM dd',
                        ).format(DateTime.now()).toUpperCase(),
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.elevatedSurface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.borderLight,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x153928D8),
                              blurRadius: 30,
                              spreadRadius: -5,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: controller.todayReminders
                              .map(
                                (r) => Padding(
                                  padding: EdgeInsets.only(bottom: 16),
                                  child: _buildDynamicTimeCard(r),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      SizedBox(height: 32),
                    ],

                    // Tomorrow Section
                    if (controller.tomorrowReminders.isNotEmpty) ...[
                      _buildSectionHeader('Tomorrow'),
                      SizedBox(height: 16),
                      ...controller.tomorrowReminders
                          .map(
                            (r) => Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: _buildDynamicTimeCard(r, isPill: false),
                            ),
                          )
                          ,
                      SizedBox(height: 32),
                    ],

                    // Upcoming Section
                    if (controller.upcomingReminders.isNotEmpty) ...[
                      _buildSectionHeader('Upcoming'),
                      SizedBox(height: 16),
                      ...controller.upcomingReminders
                          .map(
                            (r) => Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: _buildDynamicDateCard(r),
                            ),
                          )
                          ,
                    ],

                    if (controller.todayReminders.isEmpty &&
                        controller.tomorrowReminders.isEmpty &&
                        controller.upcomingReminders.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 100),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 64,
                                color: AppColors.softText.withValues(alpha: 0.3),
                              ),
                              SizedBox(height: 16),
                              Text(
                                controller.searchQuery.value.isEmpty
                                    ? 'No reminders found'
                                    : 'No matches for "${controller.searchQuery.value}"',
                                style: TextStyle(
                                  color: AppColors.softText,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'planner_fab',
        onPressed: () =>
            Get.to(() => AddReminderView(), binding: ReminderBinding()),
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      title: Obx(
        () => controller.isSearchActive.value
            ? TextField(
                controller: controller.searchController,
                autofocus: true,
                onChanged: (v) => controller.updateSearchQuery(v),
                style: TextStyle(color: AppColors.darkText, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search tasks or events...',
                  hintStyle: TextStyle(color: AppColors.softText),
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.close_rounded, color: AppColors.softText),
                    onPressed: () => controller.toggleSearch(),
                  ),
                ),
              )
            : Text(
                'Planner',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
      actions: [
        Obx(
          () => !controller.isSearchActive.value
              ? IconButton(
                  icon: Icon(
                    Icons.search_rounded,
                    color: AppColors.softText,
                    size: 24,
                  ),
                  onPressed: () => controller.toggleSearch(),
                )
              : SizedBox.shrink(),
        ),
        SizedBox(width: 8),
        Container(
          margin: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Obx(
            () => Row(
              children: [
                GestureDetector(
                  onTap: () => controller.isCalendarView.value = false,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: AppColors.borderLight),
                      ),
                      color: !controller.isCalendarView.value
                          ? AppColors.elevatedSurface
                          : Colors.transparent,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(8),
                      ),
                    ),
                    child: Icon(
                      Icons.view_list_rounded,
                      color: !controller.isCalendarView.value
                          ? AppColors.primary
                          : AppColors.softText,
                      size: 18,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.isCalendarView.value = true,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: controller.isCalendarView.value
                          ? AppColors.elevatedSurface
                          : Colors.transparent,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(8),
                      ),
                    ),
                    child: Icon(
                      Icons.calendar_today_rounded,
                      color: controller.isCalendarView.value
                          ? AppColors.primary
                          : AppColors.softText,
                      size: 17,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 20),
      ],
    );
  }

  AppBar _buildSelectionAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded, color: Colors.white),
        onPressed: () => controller.toggleSelectionMode(false),
      ),
      title: Obx(
        () => Text(
          '${controller.selectedReminders.length} Selected',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.done_all_rounded, color: Colors.white),
          tooltip: 'Mark Completed',
          onPressed: () => controller.completeSelected(),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
          tooltip: 'Delete',
          onPressed: () => _showBulkDeleteConfirmation(),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _showBulkDeleteConfirmation() {
    Get.defaultDialog(
      title: "Delete Items",
      barrierDismissible: true,
      middleText:
          "Are you sure you want to delete ${controller.selectedReminders.length} items?",
      textConfirm: "Delete",
      textCancel: "Cancel",
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () {
        Get.back();
        controller.deleteSelected();
      },
    );
  }

  Widget _buildFilters() {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All'),
            SizedBox(width: 12),
            _buildFilterChip('Tasks'),
            SizedBox(width: 12),
            _buildFilterChip('Events'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = controller.selectedFilter.value == label;
    return GestureDetector(
      onTap: () => controller.setFilter(label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: isSelected ? null : Border.all(color: AppColors.borderLight),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Color(0x333928D8),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.darkText,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildOptimizeChip(bool isLoading) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF553FE8), const Color(0xFF2F23B9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0x403928D8),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else
            Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text(
            isLoading
                ? 'Analyzing schedule...'
                : 'Optimize my schedule using AI',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              letterSpacing: 0.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {String? badgeText}) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.darkText,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (badgeText != null) ...[
          SizedBox(width: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.elevatedSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDynamicTimeCard(Reminder r, {bool isPill = true}) {
    final displayTime = _formatTime(r.time);
    final timeParts = displayTime.split(' ');
    final formattedTime = timeParts.length > 1
        ? '${timeParts[0]}\n${timeParts[1]}'
        : displayTime;

    Color indicatorColor = r.type == 'Event'
        ? AppColors.primary
        : const Color(0xFF2E8B57); // Low (Green)
    if (r.type != 'Event' && r.priority == 'High') {
      indicatorColor = const Color(0xFFD32F2F); // High (Red)
    } else if (r.type != 'Event' && r.priority == 'Medium') {
      indicatorColor = const Color(0xFFE67E22); // Medium (Orange)
    }

    final isSelected = controller.isReminderSelected(r);
    final isSelectionMode = controller.isSelectionMode.value;

    return GestureDetector(
      onLongPress: () {
        if (!isSelectionMode) {
          controller.toggleReminderSelection(r);
        }
      },
      onTap: () {
        if (isSelectionMode) {
          controller.toggleReminderSelection(r);
        } else {
          Get.to(() => EventDetailsView(), arguments: r);
        }
      },
      child: PremiumCard(
        backgroundColor: isSelected
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.surface,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.borderLight,
          width: isSelected ? 2 : 1,
        ),
        padding: const EdgeInsets.all(20),
        borderRadius: 16,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isSelectionMode) ...[
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: isSelected ? AppColors.primary : AppColors.softText,
                size: 22,
              ),
              const SizedBox(width: 16),
            ],
            SizedBox(
              width: 50,
              child: Text(
                formattedTime,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF8C95C6),
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppColors.borderLight,
              margin: EdgeInsets.symmetric(horizontal: 16),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: TextStyle(
                      color: r.isCompleted
                          ? AppColors.softText.withValues(alpha: 0.7)
                          : AppColors.darkText,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: r.isCompleted
                          ? AppColors.borderLight
                          : AppColors.elevatedSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      r.type.toUpperCase(),
                      style: TextStyle(
                        color: r.isCompleted
                            ? AppColors.softText.withValues(alpha: 0.5)
                            : AppColors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: isPill ? 6 : 12,
              height: isPill ? 16 : 12,
              decoration: BoxDecoration(
                color: r.isCompleted ? Color(0xFF00C853) : indicatorColor,
                borderRadius: isPill ? BorderRadius.circular(4) : null,
                shape: isPill ? BoxShape.rectangle : BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicDateCard(Reminder r) {
    final dateStr = DateFormat('MMM dd\nEEE').format(r.date).toUpperCase();

    Color indicatorColor = r.type == 'Event'
        ? AppColors.primary
        : const Color(0xFF2E8B57); // Low
    if (r.type != 'Event' && r.priority == 'High') {
      indicatorColor = const Color(0xFFD32F2F);
    } else if (r.type != 'Event' && r.priority == 'Medium') {
      indicatorColor = const Color(0xFFE67E22);
    }

    final isSelected = controller.isReminderSelected(r);
    final isSelectionMode = controller.isSelectionMode.value;

    return GestureDetector(
      onLongPress: () {
        if (!isSelectionMode) {
          controller.toggleReminderSelection(r);
        }
      },
      onTap: () {
        if (isSelectionMode) {
          controller.toggleReminderSelection(r);
        } else {
          Get.to(() => EventDetailsView(), arguments: r);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: isSelected ? 2 : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x051C2440),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isSelectionMode) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Center(
                    child: Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.softText,
                      size: 22,
                    ),
                  ),
                ),
              ],
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: Color(0xFFE0E5FF),
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(16),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 20, 20, 20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 55,
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: GoogleFonts.outfit().fontFamily,
                            ),
                            children: [
                              TextSpan(
                                text: '${dateStr.split('\n')[0]}\n',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  height: 1.4,
                                ),
                              ),
                              TextSpan(
                                text: dateStr.split('\n')[1],
                                style: TextStyle(
                                  color: AppColors.softText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: AppColors.borderLight,
                        margin: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              r.title,
                              style: TextStyle(
                                color: r.isCompleted
                                    ? AppColors.softText.withValues(alpha: 0.7)
                                    : AppColors.darkText,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.elevatedSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                r.type.toUpperCase(),
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: r.isCompleted
                              ? Color(0xFF00C853)
                              : indicatorColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- CALENDAR VIEW UI ----

  Widget _buildCalendarLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCalendarGrid(),
        SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(
              () => Text(
                DateFormat(
                  'EEEE, MMM dd',
                ).format(controller.selectedDay.value).toUpperCase(),
                style: TextStyle(
                  color: AppColors.softText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Obx(
              () => Text(
                '${controller.calendarDayReminders.length} items',
                style: TextStyle(
                  color: AppColors.primary.withValues(alpha: 0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Obx(
          () => Column(
            children: controller.calendarDayReminders
                .map(
                  (r) => Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: _buildCalendarTaskCard(r),
                  ),
                )
                .toList(),
          ),
        ),
        if (controller.calendarDayReminders.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.only(top: 40),
              child: Text(
                controller.searchQuery.value.isEmpty
                    ? 'No events for this day'
                    : 'No matches for "${controller.searchQuery.value}"',
                style: TextStyle(color: AppColors.softText),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCalendarGrid() {
    return Obx(() {
      final now = controller.focusedDay.value;
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

      int prevMonthDays = firstDayOfMonth.weekday - 1;
      if (prevMonthDays < 0) prevMonthDays = 6;

      return Container(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Color(0x051C2440),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(now),
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: controller.jumpToToday,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Today',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    IconButton(
                      icon: Icon(Icons.chevron_left_rounded),
                      onPressed: () {
                        controller.focusedDay.value = DateTime(
                          now.year,
                          now.month - 1,
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right_rounded),
                      onPressed: () {
                        controller.focusedDay.value = DateTime(
                          now.year,
                          now.month + 1,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (day) => SizedBox(
                      width: 32,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.softText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 16,
              ),
              itemCount: prevMonthDays + lastDayOfMonth.day,
              itemBuilder: (context, index) {
                if (index < prevMonthDays) return _calDay('', isDim: true);

                final dayNum = index - prevMonthDays + 1;
                final currentDay = DateTime(now.year, now.month, dayNum);
                final today = DateTime.now();
                final isToday =
                    dayNum == today.day &&
                    now.month == today.month &&
                    now.year == today.year;
                final isSelected =
                    controller.selectedDay.value.day == dayNum &&
                    controller.selectedDay.value.month == now.month &&
                    controller.selectedDay.value.year == now.year;

                final hasReminders = controller.hasReminderOn(currentDay);

                return GestureDetector(
                  onTap: () => controller.selectDay(currentDay),
                  child: _calDay(
                    dayNum.toString(),
                    isSelected: isSelected,
                    isToday: isToday,
                    hasDot: hasReminders,
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _calDay(
    String day, {
    bool isDim = false,
    bool isSelected = false,
    bool isToday = false,
    bool hasDot = false,
  }) {
    return Container(
      decoration: isSelected
          ? BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : isToday
          ? BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 1.5),
              shape: BoxShape.circle,
            )
          : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            day,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : (isDim
                        ? const Color(0xFFC4C9D6)
                        : (isToday ? AppColors.primary : AppColors.darkText)),
              fontSize: 14,
              fontWeight: (isSelected || isToday)
                  ? FontWeight.w800
                  : FontWeight.w500,
            ),
          ),
          if (hasDot && day.isNotEmpty && !isSelected)
            Positioned(
              bottom: 6,
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xFF8C95C6),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarTaskCard(Reminder r) {
    Color borderColor = r.type == 'Event'
        ? AppColors.primary
        : const Color(0xFF2E8B57); // Low
    if (r.isCompleted) {
      borderColor = const Color(0xFF00C853); // Green for completed
    } else if (r.type != 'Event' && r.priority == 'High') {
      borderColor = const Color(0xFFD32F2F);
    } else if (r.type != 'Event' && r.priority == 'Medium') {
      borderColor = const Color(0xFFE67E22);
    }

    return GestureDetector(
      onTap: () => Get.to(() => EventDetailsView(), arguments: r),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: borderColor, width: 4)),
          boxShadow: [
            BoxShadow(
              color: Color(0x05000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: TextStyle(
                      color: r.isCompleted
                          ? AppColors.softText.withValues(alpha: 0.7)
                          : AppColors.darkText,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    r.type == 'Event' ? r.type : '${r.type} • ${r.priority}',
                    style: TextStyle(color: AppColors.softText, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              _formatTime(r.time),
              style: TextStyle(
                color: r.isCompleted
                    ? AppColors.softText.withValues(alpha: 0.5)
                    : AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String time) {
    final normalized = time
        .replaceAll('\u202F', ' ')
        .replaceAll('\u00A0', ' ')
        .trim();
    final match = RegExp(
      r'^(\d{1,2})([:.])(\d{1,2})(?:\s*([AaPp][Mm]))?$',
    ).firstMatch(normalized);

    if (match == null) return normalized;

    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(3)!);
    final period = match.group(4);

    if (hour == null || minute == null || minute > 59) return normalized;

    if (period != null) {
      final normalizedPeriod = period.toLowerCase();
      if (normalizedPeriod == 'pm' && hour < 12) hour += 12;
      if (normalizedPeriod == 'am' && hour == 12) hour = 0;
    }

    if (hour < 0 || hour > 23) return normalized;

    return DateFormat('h:mm a').format(DateTime(0, 1, 1, hour, minute));
  }
}
