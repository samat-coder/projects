import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/profile_view_model.dart';

class ProfileDialogs {
  static void showEditProfileDialog(
    BuildContext context,
    ProfileViewModel controller,
  ) {
    final nameController = TextEditingController(
      text: controller.userName.value,
    );
    final bioController = TextEditingController(text: controller.userBio.value);

    controller.tempProfileImagePath.value = controller.profileImagePath.value;

    final bool isDark = controller.darkModeEnabled.value;
    final Color cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final Color titleColor = isDark
        ? const Color(0xFFF8FAFC)
        : AppColors.darkText;
    final Color bodyColor = isDark
        ? const Color(0xFFE2E8F0)
        : AppColors.darkText;
    final Color mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.softText;
    final Color backgroundColor = isDark
        ? const Color(0xFF08111F)
        : AppColors.background;

    Get.bottomSheet(
      Builder(
        builder: (bottomSheetContext) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Edit Profile',
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: GestureDetector(
                      onTap: () => _showImageSourceBottomSheet(
                        context,
                        controller,
                        isDark,
                        backgroundColor,
                        cardColor,
                        titleColor,
                        bodyColor,
                      ),
                      child: Stack(
                        children: [
                          Obx(() {
                            final hasImage =
                                controller
                                    .tempProfileImagePath
                                    .value
                                    .isNotEmpty &&
                                File(
                                  controller.tempProfileImagePath.value,
                                ).existsSync();
                            return Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF67E8F9)
                                      : AppColors.primary,
                                  width: 2,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: CircleAvatar(
                                  radius: 38,
                                  backgroundColor: backgroundColor,
                                  backgroundImage: hasImage
                                      ? FileImage(
                                          File(
                                            controller
                                                .tempProfileImagePath
                                                .value,
                                          ),
                                        )
                                      : null,
                                  child: hasImage
                                      ? null
                                      : Text(
                                          controller.userName.value.isNotEmpty
                                              ? controller.userName.value[0]
                                                    .toUpperCase()
                                              : 'U',
                                          style: TextStyle(
                                            color: isDark
                                                ? const Color(0xFF67E8F9)
                                                : AppColors.primary,
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            );
                          }),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF67E8F9)
                                    : AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: cardColor, width: 2),
                              ),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                color: isDark
                                    ? const Color(0xFF08111F)
                                    : Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildEditField(
                    'Name',
                    nameController,
                    Icons.person_outline,
                    mutedColor,
                    bodyColor,
                    backgroundColor,
                    isDark,
                  ),
                  const SizedBox(height: 20),
                  _buildEditField(
                    'Bio',
                    bioController,
                    Icons.info_outline_rounded,
                    mutedColor,
                    bodyColor,
                    backgroundColor,
                    isDark,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text(
                          'Cancel',
                          style: TextStyle(color: mutedColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          controller.updateProfile(
                            nameController.text.trim(),
                            bioController.text.trim(),
                          );
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  static Widget _buildEditField(
    String label,
    TextEditingController textController,
    IconData icon,
    Color mutedColor,
    Color bodyColor,
    Color backgroundColor,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: textController,
          style: TextStyle(color: bodyColor),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: isDark ? const Color(0xFF67E8F9) : AppColors.primary,
              size: 20,
            ),
            filled: true,
            fillColor: backgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            hintText: 'Enter your $label',
            hintStyle: TextStyle(color: mutedColor.withValues(alpha: 0.5)),
          ),
        ),
      ],
    );
  }

  static void _showImageSourceBottomSheet(
    BuildContext context,
    ProfileViewModel controller,
    bool isDark,
    Color backgroundColor,
    Color cardColor,
    Color titleColor,
    Color bodyColor,
  ) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile Photo',
              style: TextStyle(
                color: titleColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(
                Icons.photo_library_rounded,
                color: isDark ? const Color(0xFF67E8F9) : AppColors.primary,
              ),
              title: Text(
                'Choose from Gallery',
                style: TextStyle(color: bodyColor),
              ),
              onTap: () {
                Get.back();
                controller.pickTempProfileImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.camera_alt_rounded,
                color: isDark ? const Color(0xFF67E8F9) : AppColors.primary,
              ),
              title: Text('Take a Photo', style: TextStyle(color: bodyColor)),
              onTap: () {
                Get.back();
                controller.pickTempProfileImage(ImageSource.camera);
              },
            ),
            Obx(() {
              if (controller.tempProfileImagePath.value.isNotEmpty &&
                  File(controller.tempProfileImagePath.value).existsSync()) {
                return ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Get.back();
                    controller.removeTempProfileImage();
                  },
                );
              }
              return const SizedBox.shrink();
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
