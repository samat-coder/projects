import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/responsive.dart';
import '../../../data/model/home_model.dart';
import '../../save_pdf/pdfList_view.dart';
import '../home_controller.dart';

class QuickToolsGrid extends GetView<HomeController> {
  const QuickToolsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final crossAxisCount = context.adaptiveColumns(phone: 2, tablet: 3, largeTablet: 4);
    final spacing = context.gap(14);
    final isTabletLayout = MediaQuery.sizeOf(context).width >= 600;
    final items = [
      const QuickToolData(
        title: 'Business Compare',
        subtitle: 'Compare your\nbusiness other',
        icon: Icons.lightbulb_outline_rounded,
        iconBackground: Color(0xFFF0E9FF),
        iconColor: Color(0xFF8B5CFF),
      ),
      QuickToolData(
        title: 'Market Competitor',
        subtitle: 'Analyze competitors\nin your market',
        icon: Icons.radar_rounded,
        iconBackground: theme.primaryColor.withValues(alpha: 0.1),
        iconColor: theme.primaryColor,
      ),
      const QuickToolData(
        title: 'My Plan',
        subtitle: 'View and manage\nyour business plans',
        icon: Icons.description_outlined,
        iconBackground: Color(0xFFE8FBF1),
        iconColor: Color(0xFF2CBC73),
      ),
      const QuickToolData(
        title: 'Download PDF',
        subtitle: 'Download your plan\nas PDF',
        icon: Icons.picture_as_pdf_outlined,
        iconBackground: Color(0xFFFFEFE8),
        iconColor: Color(0xFFFF7A45),
      ),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: isTabletLayout ? 1.08 : 1.10,
      ),
      itemBuilder: (context, index) {
        final data = items[index];
        return QuickToolCard(
          data: data,
          onTap: () {
            if (data.title == 'My Plan') {
              controller.selectTab(1);
            } else if (data.title == 'Market Competitor') {
              Get.toNamed('/market_comapetitor');
            } else if (data.title == 'Business Compare') {
              Get.toNamed('/business-competitor');
            }else if (data.title == 'Download PDF') {
              Get.to(() => PdfListScreen());
            } else {
              Get.snackbar('Coming Soon', '${data.title} feature is in development.');
            }
          },
        );
      },
    );
  }
}

class QuickToolCard extends StatelessWidget {
  const QuickToolCard({super.key, required this.data, required this.onTap});

  final QuickToolData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.dividerColor),
          boxShadow: isDark ? [] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: EdgeInsets.all(context.gap(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: context.gap(42),
                  height: context.gap(42),
                  decoration: BoxDecoration(
                    color: data.iconBackground,
                    borderRadius: BorderRadius.circular(context.radius(14)),
                  ),
                  child: Icon(data.icon, color: data.iconColor, size: context.scale(22)),
                ),
                const Spacer(),
                Container(
                  width: context.gap(28),
                  height: context.gap(28),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: context.scale(16),
                    color: theme.textTheme.labelSmall?.color,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              data.title,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: context.scale(16), fontWeight: FontWeight.w800),
            ),
            SizedBox(height: context.gap(4)),
            Text(
              data.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: context.scale(12), height: 1.4, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
