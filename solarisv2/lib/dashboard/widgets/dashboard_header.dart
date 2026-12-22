import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/tactile_scale.dart';
import '../dashboard_model.dart';

/// Top header displaying the brand eyebrow, page title, and signed-in user pill.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.user,
    this.onUserTap,
  });

  final String eyebrow;
  final String title;
  final DashboardUser user;
  final VoidCallback? onUserTap;

  @override
  Widget build(BuildContext context) {
    final avatarSize = Responsive.r(34, min: 30, max: 38);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                eyebrow,
                style: TextStyle(
                  fontSize: Responsive.sp(13, min: 12, max: 14.5),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF433F7B),
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(30, min: 25, max: 34),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2F3570),
                  letterSpacing: -0.7,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        TactileScale(
          onTap: onUserTap,
          enableHaptic: true,
          pressedScale: 0.96,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              Responsive.r(6, min: 5, max: 7),
              Responsive.r(6, min: 5, max: 7),
              Responsive.r(16, min: 13, max: 18),
              Responsive.r(6, min: 5, max: 7),
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.65),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF312E81).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFF634AE8),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    user.initial,
                    style: TextStyle(
                      fontSize: Responsive.sp(14.5, min: 13, max: 16),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(14, min: 13, max: 15.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
