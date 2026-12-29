import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../company_code/company_code_page.dart';
import '../new_booking/api_cache_ttl_5min/new_booking_cache.dart';
import '../services/token_storage.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import 'tactile_scale.dart';

/// Shared top app bar used across main shell pages (Leads, Tasks, etc.).
class SolarisAppBar extends StatelessWidget {
  const SolarisAppBar({
    super.key,
    required this.title,
    this.eyebrow = 'Solaris',
    this.count,
    this.trailing,
    this.bottom,
    this.horizontalPadding,
  });

  final String title;
  final String eyebrow;
  final int? count;
  final Widget? trailing;
  final Widget? bottom;
  final double? horizontalPadding;

  Future<void> _logout(BuildContext context) async {
    await TokenStorage.instance.clearToken();
    await NewBookingCache.instance.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const CompanyCodePage()),
      (_) => false,
    );
  }

  void _showProfileMenu(BuildContext context) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              color: AppColors.surface.withValues(alpha: 0.94),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFDC2626),
                          size: 20,
                        ),
                      ),
                      title: const Text(
                        'Log out',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _logout(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hPad = horizontalPadding ?? Responsive.w(0.042, min: 14, max: 20);
    final trailingWidget =
        trailing ??
        TactileScale(
          onTap: () => _showProfileMenu(context),
          enableHaptic: true,
          pressedScale: 0.92,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: Responsive.r(42, min: 36, max: 48),
            height: Responsive.r(42, min: 36, max: 48),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Text(
              'S',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.45)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow,
                        style: TextStyle(
                          fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          color: AppColors.primary,
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: Responsive.sp(25, min: 22, max: 28),
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: AppColors.textPrimary,
                              height: 1.15,
                            ),
                          ),
                          if (count != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: Responsive.sp(12, min: 11, max: 13),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                trailingWidget,
              ],
            ),
          ),
          ?bottom,
        ],
      ),
    );
  }
}
