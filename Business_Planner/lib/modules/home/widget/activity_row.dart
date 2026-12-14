import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/model/home_model.dart';
import '../home_controller.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final theme = Theme.of(context);

    return Obx(() {
      final cards = [
        ActivityData(
          value: '${controller.totalPlansCount}',
          label: 'Total Plans',
          lineColor: theme.primaryColor,
          tint: theme.primaryColor.withValues(alpha: 0.1),
          icon: Icons.receipt_long_rounded,
        ),

        ActivityData(
          value: '${controller.savedPdfs.length}',
          label: 'PDF Saved',
          lineColor: const Color(0xFFFF8555),
          tint: Colors.deepOrangeAccent.withValues(alpha: 0.1),
          icon: Icons.file_download_outlined,
        ),
      ];

      return Row(
        children: List.generate(
          cards.length,
          (index) => Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == cards.length - 1 ? 0 : 12),
              child: ActivityCard(data: cards[index]),
            ),
          ),
        ),
      );
    });
  }
}

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.data});

  final ActivityData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: data.tint,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: data.lineColor.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: theme.cardColor.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, size: 16, color: data.lineColor),
          ),
          const SizedBox(height: 14),
          Text(
            data.value,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: data.lineColor,
              letterSpacing: -1,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}


// class SparklinePainter extends CustomPainter {
//   final Color color;
//
//   SparklinePainter(this.color);
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 2.5
//       ..strokeCap = StrokeCap.round
//       ..strokeJoin = StrokeJoin.round;
//
//     final path = Path();
//     path.moveTo(0, size.height * 0.7);
//     path.quadraticBezierTo(
//       size.width * 0.2,
//       size.height * 0.2,
//       size.width * 0.4,
//       size.height * 0.6,
//     );
//     path.quadraticBezierTo(
//       size.width * 0.6,
//       size.height * 0.9,
//       size.width * 0.8,
//       size.height * 0.3,
//     );
//     path.lineTo(size.width, size.height * 0.5);
//
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
