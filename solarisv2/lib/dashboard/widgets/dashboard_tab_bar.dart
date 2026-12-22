import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/tactile_scale.dart';
import '../dashboard_model.dart';

/// Horizontally scrollable pill tabs paired with a fixed filter action button.
class DashboardTabBar extends StatelessWidget {
  const DashboardTabBar({
    super.key,
    required this.tabs,
    required this.selectedTab,
    required this.onTabSelected,
    required this.onFilterTap,
    this.hasActiveFilter = false,
  });

  final List<DashboardTab> tabs;
  final DashboardTab selectedTab;
  final ValueChanged<DashboardTab> onTabSelected;
  final VoidCallback onFilterTap;
  final bool hasActiveFilter;

  @override
  Widget build(BuildContext context) {
    final filterSize = Responsive.r(44, min: 40, max: 48);

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.hardEdge,
            child: Row(
              children: List.generate(tabs.length, (index) {
                final tab = tabs[index];
                final isSelected = tab == selectedTab;

                return Padding(
                  padding: EdgeInsets.only(
                    right: index == tabs.length - 1 ? 0 : 10,
                    top: 2,
                    bottom: 4,
                  ),
                  child: _DashboardTabPill(
                    label: tab.label,
                    isSelected: isSelected,
                    onTap: () => onTabSelected(tab),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(width: 10),
        TactileScale(
          onTap: onFilterTap,
          enableHaptic: true,
          pressedScale: 0.92,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: filterSize,
                height: filterSize,
                decoration: BoxDecoration(
                  color: hasActiveFilter
                      ? const Color(0xFFD5D3FF)
                      : const Color(0xFFE7E8FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasActiveFilter
                        ? const Color(0xFF8E88F7)
                        : const Color(0xFFDADCFB),
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: Responsive.r(20, min: 18, max: 22),
                  color: const Color(0xFF2F3570),
                ),
              ),
              if (hasActiveFilter)
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardTabPill extends StatelessWidget {
  const _DashboardTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactileScale(
      onTap: onTap,
      enableHaptic: true,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.w(0.052, min: 18, max: 24),
          vertical: Responsive.h(0.013, min: 10, max: 13),
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFD6D4FF), Color(0xFFC6C5FF)],
                )
              : null,
          color: isSelected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFB3B0FA)
                : AppColors.border.withValues(alpha: 0.75),
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF6366F1).withValues(alpha: 0.16)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: isSelected ? 10 : 6,
              offset: Offset(0, isSelected ? 4 : 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: Responsive.sp(13.5, min: 12.5, max: 15),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected
                ? const Color(0xFF2E3178)
                : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
