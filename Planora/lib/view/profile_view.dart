import 'dart:io';
import 'package:flutter/material.dart';
import 'package:smart_assistent/theme/app_colors.dart';
import 'package:smart_assistent/view_model/profile_view_model.dart';
import 'package:get/get.dart';
import 'package:smart_assistent/widgets/profile_dialogs.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_assistent/services/iap_service.dart';
import 'package:smart_assistent/view/paywall_view.dart';

class ProfileView extends GetView<ProfileViewModel> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          backgroundColor: _backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Profile',
            style: TextStyle(
              color: _titleColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: AnimatedContainer(
          duration: Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: controller.darkModeEnabled.value
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF08111F), Color(0xFF111827)],
                  )
                : null,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                _buildUserCard(context)
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: -0.05, end: 0, curve: Curves.easeOutQuart),
                SizedBox(height: 16),
                _buildPremiumCard(context)
                    .animate(delay: 50.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuart),
                SizedBox(height: 16),
                _buildSettingsCard()
                    .animate(delay: 80.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuart),
                SizedBox(height: 16),
                _buildSoundCard(context)
                    .animate(delay: 160.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuart),
                SizedBox(height: 16),
                _buildDataActionCard()
                    .animate(delay: 240.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuart),
                SizedBox(height: 32),
                Obx(
                  () => Text(
                    'Version ${controller.appVersion.value}',
                    style: TextStyle(
                      color: _mutedColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ).animate(delay: 300.ms).fadeIn(),
                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool get _isDark => controller.darkModeEnabled.value;

  Color get _backgroundColor =>
      _isDark ? Color(0xFF08111F) : AppColors.background;

  Color get _cardColor => _isDark ? Color(0xFF111827) : Colors.white;

  Color get _titleColor => _isDark ? Color(0xFFF8FAFC) : AppColors.darkText;

  Color get _bodyColor => _isDark ? Color(0xFFE2E8F0) : AppColors.darkText;

  Color get _mutedColor => _isDark ? Color(0xFF94A3B8) : AppColors.softText;

  Color get _tileIconBg => _isDark ? Color(0xFF1E293B) : Color(0xFFF0EFFF);

  Color get _tileBorder => _isDark ? Color(0xFF263244) : Colors.transparent;

  List<BoxShadow> get _cardShadow => _isDark
      ? [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ]
      : [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ];

  LinearGradient get _activeSwitchGradient => LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF06B6D4)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  Gradient _gradientForIcon(IconData icon) {
    if (icon == Icons.notifications_none_rounded) {
      return LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]);
    }
    if (icon == Icons.dark_mode_outlined || icon == Icons.nights_stay_rounded) {
      return LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF4338CA)]);
    }
    if (icon == Icons.auto_awesome_rounded) {
      return LinearGradient(colors: [Color(0xFFEC4899), Color(0xFFBE185D)]);
    }
    if (icon == Icons.volume_up_rounded) {
      return LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]);
    }
    return LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)]);
  }

  Widget _buildUserCard(BuildContext context) {
    return GestureDetector(
      onTap: () => ProfileDialogs.showEditProfileDialog(context, controller),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: _isDark
              ? LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [Colors.white, Color(0xFFF8FAFC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          border: Border.all(
            color: _isDark
                ? Color(0xFF38BDF8).withValues(alpha: 0.3)
                : AppColors.primary.withValues(alpha: 0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: _isDark
              ? [
                  BoxShadow(
                    color: Color(0x3338BDF8),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                children: [
                  Obx(() {
                    final hasImage =
                        controller.profileImagePath.value.isNotEmpty &&
                        File(controller.profileImagePath.value).existsSync();
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _isDark
                              ? Color(0xFF67E8F9)
                              : AppColors.primary,
                          width: 2,
                        ),
                        boxShadow: _isDark
                            ? [
                                BoxShadow(
                                  color: Color(0x5538BDF8),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(2.0),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: _tileIconBg,
                          backgroundImage: hasImage
                              ? FileImage(
                                  File(controller.profileImagePath.value),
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
                                    color: _isDark
                                        ? Color(0xFF67E8F9)
                                        : AppColors.primary,
                                    fontSize: 22,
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
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _isDark ? Color(0xFF67E8F9) : AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: _cardColor, width: 2),
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        color: _isDark ? Color(0xFF08111F) : Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.userName.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _titleColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    controller.userBio.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _mutedColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: _mutedColor),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return _buildBaseCard(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Obx(
            () => _buildSettingsTile(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              trailing: _buildCustomSwitch(
                isActive: controller.notificationsEnabled.value,
                onTap: () => controller.toggleNotifications(
                  !controller.notificationsEnabled.value,
                ),
                activeIcon: Icons.notifications_active_rounded,
                inactiveIcon: Icons.notifications_off_rounded,
                activeColor: Color(0xFFD97706),
                inactiveColor: Color(0xFF94A3B8),
              ),
            ),
          ),
          Obx(
            () => _buildSettingsTile(
              icon: controller.darkModeEnabled.value
                  ? Icons.nights_stay_rounded
                  : Icons.dark_mode_outlined,
              title: 'Theme',
              trailing: _buildCustomSwitch(
                isActive: controller.darkModeEnabled.value,
                onTap: () => controller.toggleDarkMode(
                  !controller.darkModeEnabled.value,
                ),
                activeIcon: Icons.dark_mode_rounded,
                inactiveIcon: Icons.wb_sunny_rounded,
                activeColor: Color(0xFF312E81),
                inactiveColor: Color(0xFFF59E0B),
              ),
            ),
          ),
          Obx(
            () => _buildSettingsTile(
              icon: Icons.auto_awesome_rounded,
              title: 'Smart AI Suggestions',
              trailing: _buildCustomSwitch(
                isActive: controller.aiSuggestionsEnabled.value,
                onTap: () => controller.toggleAiSuggestions(
                  !controller.aiSuggestionsEnabled.value,
                ),
                activeIcon: Icons.auto_awesome_rounded,
                inactiveIcon: Icons.close_rounded,
                activeColor: Color(0xFFBE185D),
                inactiveColor: Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: _gradientForIcon(icon),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: _bodyColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildCustomSwitch({
    required bool isActive,
    required VoidCallback onTap,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 54,
        height: 30,
        padding: EdgeInsets.all(3),
        decoration: BoxDecoration(
          gradient: isActive ? _activeSwitchGradient : null,
          color: isActive
              ? null
              : (_isDark ? Color(0xFF253044) : Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(15),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Color(0x5538BDF8),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedAlign(
              duration: Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: isActive
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isActive ? activeIcon : inactiveIcon,
                  color: isActive ? activeColor : inactiveColor,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoundCard(BuildContext context) {
    return _buildBaseCard(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: _gradientForIcon(Icons.volume_up_rounded),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.volume_up_rounded, color: Colors.white, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder Sound',
                  style: TextStyle(
                    color: _bodyColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Obx(
                  () => Text(
                    controller.selectedSound.value == 'iphone'
                        ? 'iPhone Tone'
                        : controller.selectedSound.value,
                    style: TextStyle(
                      color: _mutedColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showSoundPicker(context),
            child: Text(
              'Change',
              style: TextStyle(
                color: _isDark ? Color(0xFF67E8F9) : AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSoundPicker(BuildContext context) {
    final sounds = [
      {'name': 'Default System', 'file': 'default'},
      {'name': 'iPhone Tone', 'file': 'iphone'},
    ];
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Reminder Sound',
              style: TextStyle(
                color: _titleColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            ...sounds.map(
              (s) => ListTile(
                title: Text(s['name']!, style: TextStyle(color: _bodyColor)),
                trailing: Obx(
                  () => controller.selectedSound.value == s['file']
                      ? Icon(
                          Icons.check_circle,
                          color: _isDark
                              ? Color(0xFF67E8F9)
                              : AppColors.primary,
                        )
                      : SizedBox.shrink(),
                ),
                onTap: () {
                  controller.changeSound(s['file']!);
                  Get.back();
                },
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDataActionCard() {
    return _buildBaseCard(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => controller.exportData(),
            child: _buildActionTile(
              icon: Icons.download_rounded,
              title: 'Export Data',
              color: _bodyColor,
              iconColor: _mutedColor,
              trailing: Icon(
                Icons.open_in_new_rounded,
                color: _mutedColor,
                size: 20,
              ),
            ),
          ),
          SizedBox(height: 8),
          GestureDetector(
            onTap: () => controller.resetAllData(),
            child: _buildActionTile(
              icon: Icons.delete_forever_outlined,
              title: 'Reset All Data',
              color: AppColors.redColor,
              iconColor: AppColors.redColor,
              trailing: SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required Color color,
    required Color iconColor,
    required Widget trailing,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildBaseCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor,
        border: Border.all(color: _tileBorder),
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cardShadow,
      ),
      child: child,
    );
  }

  Widget _buildPremiumCard(BuildContext context) {
    final iapService = IapService.instance;
    return Obx(() {
      final isPremium = iapService.isPremium.value;
      if (isPremium) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: const Color(0xFF818CF8).withValues(alpha: 0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                blurRadius: 15,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFF818CF8),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planora Premium Active',
                      style: TextStyle(
                        color: _titleColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Enjoy unlimited AI tools & ad-free experience.',
                      style: TextStyle(
                        color: _mutedColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      } else {
        return InkWell(
          onTap: () => Get.to(() => const PaywallView()),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isDark
                    ? [const Color(0xFF1E1B4B), const Color(0xFF311042)]
                    : [const Color(0xFFEEF2FF), const Color(0xFFFDF2F8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFF6366F1),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upgrade to Premium',
                        style: TextStyle(
                          color: _titleColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Unlock unlimited AI & ad-free experience.',
                        style: TextStyle(
                          color: _mutedColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Color(0xFF6366F1),
                ),
              ],
            ),
          ),
        );
      }
    });
  }
}
