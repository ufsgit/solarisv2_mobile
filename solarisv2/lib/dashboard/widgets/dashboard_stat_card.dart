import 'package:flutter/material.dart';

import '../../theme/responsive.dart';
import '../../widgets/tactile_scale.dart';
import '../dashboard_model.dart';

/// Pastel KPI card with icon badge, action arrow, bold metric, and progress bar.
class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({
    super.key,
    required this.item,
    required this.totalCount,
    this.onTap,
  });

  final DashboardStatCardModel item;
  final int totalCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final percentage = item.percentageOf(totalCount);
    final progress = item.progressOf(totalCount);
    final cardRadius = Responsive.r(22, min: 18, max: 26);
    final iconBoxSize = Responsive.r(42, min: 38, max: 48);
    final arrowSize = Responsive.r(30, min: 27, max: 34);

    return TactileScale(
      onTap: onTap,
      enableHaptic: true,
      pressedScale: 0.96,
      child: Container(
        padding: EdgeInsets.all(Responsive.r(16, min: 13, max: 20)),
        decoration: BoxDecoration(
          color: item.backgroundColor,
          borderRadius: BorderRadius.circular(cardRadius),
          border: Border.all(color: item.borderColor),
          boxShadow: [
            BoxShadow(
              color: item.accentColor.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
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
                  width: iconBoxSize,
                  height: iconBoxSize,
                  decoration: BoxDecoration(
                    color: item.iconBackgroundColor,
                    borderRadius: BorderRadius.circular(
                      Responsive.r(13, min: 11, max: 15),
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    size: Responsive.r(20, min: 18, max: 23),
                    color: item.accentColor,
                  ),
                ),
                Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: item.accentColor.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.north_east_rounded,
                    size: Responsive.r(16, min: 14, max: 18),
                    color: item.accentColor,
                  ),
                ),
              ],
            ),
            const Spacer(flex: 3),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: Responsive.sp(13.5, min: 12, max: 15),
                fontWeight: FontWeight.w600,
                color: item.accentColor,
                height: 1.2,
              ),
            ),
            SizedBox(height: Responsive.h(0.005, min: 3, max: 6)),
            Text(
              '${item.count}',
              style: TextStyle(
                fontSize: Responsive.sp(34, min: 28, max: 40),
                fontWeight: FontWeight.w800,
                color: item.accentColor,
                letterSpacing: -0.8,
                height: 1.05,
              ),
            ),
            const Spacer(flex: 2),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: item.accentColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: Responsive.h(0.009, min: 6, max: 10)),
            Text(
              '$percentage% of total',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                fontWeight: FontWeight.w600,
                color: item.accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
