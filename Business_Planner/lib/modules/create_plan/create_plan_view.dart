import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/responsive.dart';
import '../../app/routes/app_routes.dart';
import '../../data/model/business_model.dart';
import 'create_plan_controller.dart';

class CreatePlanView extends GetView<CreatePlanController> {
  const CreatePlanView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTabletLayout = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Decorative Background Orbs
            Positioned(
              top: -context.hp(0.07), left: -context.wp(0.18),
              child: _BlurOrb(size: context.scale(220, min: 0.85, max: 1.35), colors: [theme.primaryColor.withValues(alpha: 0.12), Colors.transparent]),
            ),
            Positioned(
              right: -context.wp(0.1), top: context.hp(0.12),
              child: _BlurOrb(size: context.scale(180, min: 0.85, max: 1.3), colors: [const Color(0xFFA48BFF).withValues(alpha: 0.08), Colors.transparent]),
            ),

            Padding(
              padding: EdgeInsets.all(context.gap(10)),
              child: ResponsiveWrap(
                child: Column(
                  children: [
                  // Top Bar
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: context.gap(10), vertical: context.gap(10)),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(context.radius(18)),
                      border: Border.all(color: theme.dividerColor),
                      boxShadow: isDark ? [] : [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 18, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Container(
                            padding: EdgeInsets.all(context.gap(8)),
                            decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(context.radius(10))),
                            child: Icon(Icons.arrow_back_ios_new_rounded, size: context.scale(18), color: theme.primaryColor),
                          ),
                        ),
                        SizedBox(width: context.gap(16)),
                        Expanded(
                          child: Text(
                            'Choose your business',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(fontSize: context.scale(19), color: theme.primaryColor),
                          ),
                        ),
                        SizedBox(width: context.gap(42)),
                      ],
                    ),
                  ),

                  // Category Selector
                  SizedBox(height: context.gap(12)),
                  SizedBox(
                    height: context.gap(42),
                    child: Obx(() {
                      final currentCategory = controller.selectedCategory.value;
                      return ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: context.gap(4)),
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.categories.length,
                        separatorBuilder: (_, __) => SizedBox(width: context.gap(10)),
                        itemBuilder: (context, index) {
                          final category = controller.categories[index];
                          final selected = currentCategory == category;
                          return GestureDetector(
                            onTap: () => controller.selectCategory(category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              padding: EdgeInsets.symmetric(horizontal: context.gap(20)),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected ? theme.primaryColor : theme.cardColor,
                                borderRadius: BorderRadius.circular(context.radius(14)),
                                border: Border.all(color: selected ? theme.primaryColor : theme.dividerColor),

                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  fontSize: context.scale(14),
                                  fontWeight: FontWeight.w700,
                                  color: selected ? Colors.white : theme.textTheme.bodyMedium?.color,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),

                  // Grid of Business Types
                  SizedBox(height: context.gap(18)),
                  Expanded(
                    child: Obx(() {
                      final items = controller.filteredBusinessTypes;
                      final selectedId = controller.selectedBusinessId.value;

                      return GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          context.gap(4),
                          context.gap(4),
                          context.gap(4),
                          context.gap(80),
                        ),
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.adaptiveColumns(phone: 2, tablet: 3, largeTablet: 4),
                          crossAxisSpacing: context.gap(10),
                          mainAxisSpacing: context.gap(10),
                          childAspectRatio: isTabletLayout ? 1.0 : 1.05,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isSelected = selectedId == item.id;

                          return _BusinessGridCard(
                            item: item,
                            selected: isSelected,
                            onTap: () {
                              if (item.id == 'custom') {
                                _showPlanNameSheet(context, item);
                              } else {
                                controller.selectBusiness(item.id);
                              }
                            },
                          );
                        },
                      );
                    }),
                  ),
                  ],
                ),
              ),
            ),

            // Continue Button (Fixed at bottom)
            Obx(() {
              final selectedId = controller.selectedBusinessId.value;
              final name = controller.planName.value;
              final label = controller.selectedBusinessLabel;

              final isCustomReady = selectedId == 'custom' && name.isNotEmpty;
              final isStandardReady = selectedId.isNotEmpty && selectedId != 'custom';
              final showButton = isCustomReady || isStandardReady;

              return Positioned(
                left: context.inset(), right: context.inset(), bottom: context.gap(18),
                child: AnimatedScale(
                  scale: showButton ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    height: context.gap(58),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(context.radius(18)),
                      gradient: LinearGradient(
                        colors: [theme.primaryColor, theme.primaryColor.withValues(alpha: 0.8)],
                      ),
                      boxShadow: [
                        BoxShadow(color: theme.primaryColor.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 12)),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => Get.toNamed(
                        Routes.WIZARD,
                        arguments: {'businessType': label, 'planName': name},
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radius(18))),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue with $label',
                            style: TextStyle(color: Colors.white, fontSize: context.scale(16), fontWeight: FontWeight.w700),
                          ),
                          SizedBox(width: context.gap(10)),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showPlanNameSheet(BuildContext context, BusinessType item) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textController = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: item.tint, shape: BoxShape.circle),
                  child: Icon(item.icon, color: item.iconColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Custom Business Type', style: theme.textTheme.titleLarge?.copyWith(fontSize: 20)),
                      Text('What is the type of your business?', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: textController,
              autofocus: true,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: 'e.g. Organic Farm, Event Planning',
                hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)),
                filled: true,
                fillColor: theme.scaffoldBackgroundColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.dividerColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.dividerColor)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: theme.primaryColor, width: 2)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: () {
                  if (textController.text.trim().isNotEmpty) {
                    controller.planName.value = textController.text.trim();
                    controller.selectedBusinessId.value = 'custom';
                    Get.back();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: const Text('Confirm Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _BusinessGridCard extends StatelessWidget {
  const _BusinessGridCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final BusinessType item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? theme.primaryColor : theme.dividerColor,
            width: selected ? 2 : 1,
          ),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: selected ? theme.primaryColor.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.04),
              blurRadius: selected ? 20 : 18,
              offset: const Offset(0, 8),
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
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: item.tint, borderRadius: BorderRadius.circular(14)),
                  child: Icon(item.icon, color: item.iconColor, size: 24),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: theme.primaryColor, size: 24),
              ],
            ),
            const Spacer(),
            Text(
              item.title,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 4),
            Text(
              item.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlurOrb extends StatelessWidget {
  const _BlurOrb({required this.size, required this.colors});
  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: colors)),
    );
  }
}
