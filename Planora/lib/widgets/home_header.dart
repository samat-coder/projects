import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/bindings/notifications_binding.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/theme/app_styles.dart';
import 'package:smart_assistent/view_model/home_view_model.dart';
import 'package:smart_assistent/view/notifications_view.dart';
import 'package:smart_assistent/services/voice_service.dart';
import 'package:smart_assistent/widgets/profile_dialogs.dart';

import '../../view_model/profile_view_model.dart';

class HomeHeader extends StatelessWidget {
  final HomeViewModel controller;

  const HomeHeader({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.find<ProfileViewModel>();

    return SafeArea(
      bottom: false,
      child: Obx(() {
        final name = profileController.userName.value.trim();
        final bio = profileController.userBio.value.trim();
        final firstName = name.isEmpty ? 'there' : name.split(' ').first;
        final avatarInitial = name.isEmpty ? 'U' : name[0].toUpperCase();
        final hasImage =
            profileController.profileImagePath.value.isNotEmpty &&
            File(profileController.profileImagePath.value).existsSync();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 340;
            final buttonSize = isCompact ? 40.0 : 44.0;
            final actionGap = isCompact ? 8.0 : 12.0;
            final avatarSize = isCompact ? 40.0 : 44.0;
            final titleSize = isCompact ? 16.0 : 18.0;

            return Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => ProfileDialogs.showEditProfileDialog(
                      context,
                      profileController,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1F2937),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: AppStyles.softShadow,
                            image: hasImage
                                ? DecorationImage(
                                    image: FileImage(
                                      File(
                                        profileController
                                            .profileImagePath
                                            .value,
                                      ),
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: hasImage
                              ? null
                              : Center(
                                  child: Text(
                                    avatarInitial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                        ),
                        SizedBox(width: isCompact ? 10 : 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, $firstName!',
                                style: TextStyle(
                                  color: AppColors.darkText,
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                bio,
                                style: TextStyle(
                                  color: AppColors.softText,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: actionGap),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Tooltip(
                      message: "AI Voice Assistant - Add tasks hands-free",
                      child: GestureDetector(
                        onTap: () => controller.toggleVoiceCommand(),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Obx(() {
                              final isListening =
                                  Get.find<VoiceService>().isListening.value;
                              return Container(
                                width: buttonSize,
                                height: buttonSize,
                                decoration: BoxDecoration(
                                  color: isListening
                                      ? const Color(
                                          0xFF6366F1,
                                        ).withValues(alpha: 0.1)
                                      : AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isListening
                                        ? const Color(0xFF6366F1)
                                        : AppColors.borderLight,
                                    width: isListening ? 2 : 1,
                                  ),
                                  boxShadow: isListening
                                      ? [
                                          BoxShadow(
                                            color: const Color(
                                              0xFF6366F1,
                                            ).withValues(alpha: 0.4),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : AppColors.softShadow,
                                ),
                                child: Center(
                                  child: Icon(
                                    isListening
                                        ? Icons.mic_rounded
                                        : Icons.mic_none_rounded,
                                    color: const Color(0xFF6366F1),
                                    size: isCompact ? 22 : 24,
                                  ),
                                ),
                              );
                            }),
                            Positioned(
                              top: -4,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6366F1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  "AI",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: actionGap),
                GestureDetector(
                  onTap: () {
                    controller.clearNotificationBadge();
                    Get.to(
                      () => NotificationsView(),
                      binding: NotificationsBinding(),
                    );
                  },
                  child: Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.darkText,
                          size: isCompact ? 22 : 24,
                        ),
                        if (controller.hasUnreadNotifications.value)
                          Positioned(
                            top: isCompact ? 10 : 12,
                            right: isCompact ? 10 : 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }),
    );
  }
}
