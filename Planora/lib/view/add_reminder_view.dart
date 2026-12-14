import 'package:flutter/material.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/theme/responsive_layout.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/view_model/add_reminder_view_model.dart';

class AddReminderView extends GetView<AddReminderViewModel> {
  const AddReminderView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.maxFormWidth(width);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFF546078)),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Text(
            controller.isEdit.value ? 'Edit Reminder' : 'Add Reminder',
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Container(color: AppColors.borderLight, height: 1),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: maxWidth,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainInput(),
                        SizedBox(height: 16),
                        _buildReminderTypeDropdown(),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.selectDate(context),
                                child: Obx(
                                  () => _buildValueField(
                                    label: 'Date',
                                    icon: Icons.calendar_today_outlined,
                                    value: DateFormat(
                                      'MMM dd, yyyy',
                                    ).format(controller.selectedDate),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => controller.selectTime(context),
                                child: Obx(
                                  () => _buildValueField(
                                    label: 'Time',
                                    icon: Icons.access_time_outlined,
                                    value: controller.selectedTime.format(
                                      context,
                                    ),
                                    hideDropdownIcon: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Conditional fields based on Type (Repeat and Priority for Task only)
                        Obx(
                          () => controller.selectedType == 'Task'
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 16),
                                    _buildRepeatDropdown(),

                                    // Custom Days Selection
                                    Obx(
                                      () =>
                                          controller.selectedRepeat == 'Custom'
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 12),
                                                Text(
                                                  'Select Days',
                                                  style: TextStyle(
                                                    color: AppColors.softText,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: controller.weekDays.map((
                                                    day,
                                                  ) {
                                                    bool isSelected = controller
                                                        .selectedCustomDays
                                                        .contains(day);
                                                    return GestureDetector(
                                                      onTap: () => controller
                                                          .toggleCustomDay(day),
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                              vertical: 8,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: isSelected
                                                              ? AppColors
                                                                    .primary
                                                              : Colors.white,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                20,
                                                              ),
                                                          border: Border.all(
                                                            color: isSelected
                                                                ? AppColors
                                                                      .primary
                                                                : Color(
                                                                    0xFFEFF1F8,
                                                                  ),
                                                          ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Color(
                                                                0x05000000,
                                                              ),
                                                              blurRadius: 4,
                                                            ),
                                                          ],
                                                        ),
                                                        child: Text(
                                                          day,
                                                          style: TextStyle(
                                                            color: isSelected
                                                                ? Colors.white
                                                                : AppColors
                                                                      .softText,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                              ],
                                            )
                                          : SizedBox.shrink(),
                                    ),

                                    SizedBox(height: 24),
                                    Text(
                                      'Priority',
                                      style: TextStyle(
                                        color: AppColors.softText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Obx(
                                            () => _buildPriorityChip(
                                              'Low',
                                              Color(0xFFEBF7ED),
                                              Color(0xFF2E8B57),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Obx(
                                            () => _buildPriorityChip(
                                              'Medium',
                                              Color(0xFFFFF4E5),
                                              Color(0xFFE67E22),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Obx(
                                            () => _buildPriorityChip(
                                              'High',
                                              Color(0xFFFFEBEE),
                                              Color(0xFFD32F2F),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                        SizedBox(height: 16),
                        _buildRemindMeDropdown(),

                        SizedBox(height: 24),
                        Text(
                          'Notes',
                          style: TextStyle(
                            color: AppColors.softText,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 12),
                        _buildNotesField(),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: _buildSaveButton(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainInput() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x051C2440),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller.titleController,
        style: TextStyle(
          color: AppColors.darkText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: '+ Add reminder...',
          hintStyle: TextStyle(
            color: Color(0xFFC4C9D6),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        ),
      ),
    );
  }

  Widget _buildReminderTypeDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x051C2440),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: Obx(
          () => DropdownButtonFormField<String>(
            initialValue: controller.selectedType,
            decoration: InputDecoration(
              labelText: 'Reminder Type',
              labelStyle: TextStyle(
                color: AppColors.softText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              icon: Icon(
                Icons.assignment_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              border: InputBorder.none,
            ),
            items: controller.reminderTypes.map((String type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(
                  type,
                  style: TextStyle(color: AppColors.darkText, fontSize: 15),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                controller.selectedType = newValue;
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x051C2440),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: Obx(
          () => DropdownButtonFormField<String>(
            initialValue: controller.selectedRepeat,
            decoration: InputDecoration(
              labelText: 'Repeat',
              labelStyle: TextStyle(
                color: AppColors.softText,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              icon: Icon(
                Icons.repeat_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              border: InputBorder.none,
            ),
            items: controller.repeatOptions.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option,
                  style: TextStyle(color: AppColors.darkText, fontSize: 15),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                controller.selectedRepeat = newValue;
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRemindMeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Color(0x051C2440),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.remindMeOption.value,
                decoration: InputDecoration(
                  labelText: 'Remind Me',
                  labelStyle: TextStyle(
                    color: AppColors.softText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  icon: Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  border: InputBorder.none,
                ),
                items: controller.remindMeOptions.map((String option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(
                      option,
                      style: TextStyle(color: AppColors.darkText, fontSize: 15),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    controller.remindMeOption.value = newValue;
                  }
                },
              ),
            ),
          ),
        ),
        Obx(
          () => controller.remindMeOption.value == 'Custom'
              ? Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x051C2440),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: controller.customRemindController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: AppColors.darkText, fontSize: 15),
                      decoration: InputDecoration(
                        labelText: 'Minutes Before',
                        labelStyle: TextStyle(
                          color: AppColors.softText,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        hintText: 'Enter minutes...',
                        icon: Icon(
                          Icons.timer_outlined,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                )
              : SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildValueField({
    required String label,
    required IconData icon,
    required String value,
    bool hideDropdownIcon = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x051C2440),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.softText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (!hideDropdownIcon)
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.softText,
                  size: 22,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(String label, Color bgColor, Color textColor) {
    bool isSelected = controller.selectedPriority == label;
    return GestureDetector(
      onTap: () {
        controller.selectedPriority = label;
      },
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? textColor : bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: textColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0x051C2440),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller.notesController,
        maxLines: 4,
        style: TextStyle(color: AppColors.darkText, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Add notes...',
          hintStyle: TextStyle(
            color: AppColors.softText.withValues(alpha: 0.6),
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0x4D3928D8),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.saveReminder(),
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
              SizedBox(width: 8),
              Obx(
                () => Text(
                  controller.isEdit.value ? 'Update Reminder' : 'Save Reminder',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
