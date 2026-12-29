import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../detailed_page_model.dart';

/// Top header card containing avatar, lead identity, action buttons, and tab bar.
class LeadDetailHeader extends StatelessWidget {
  const LeadDetailHeader({
    super.key,
    required this.avatarInitial,
    required this.leadName,
    required this.badgeLabel,
    required this.phone,
    required this.activeTab,
    required this.taskCount,
    required this.isDeleting,
    required this.onTabSelected,
    required this.onPhoneTap,
    required this.onEditTap,
    required this.onDeleteTap,
    required this.onCancelTap,
  });

  final String avatarInitial;
  final String leadName;
  final String badgeLabel;
  final String phone;
  final LeadDetailTab activeTab;
  final int taskCount;
  final bool isDeleting;
  final ValueChanged<LeadDetailTab> onTabSelected;
  final VoidCallback onPhoneTap;
  final VoidCallback onEditTap;
  final VoidCallback onDeleteTap;
  final VoidCallback onCancelTap;

  static const Color _activeTabColor = Color(0xFFC25219);

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.044, min: 14, max: 20);
    final avatarSize = Responsive.r(50, min: 44, max: 56);

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF5D50E6), Color(0xFF4F46E5)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        avatarInitial,
                        style: TextStyle(
                          fontSize: Responsive.sp(22, min: 19, max: 25),
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  leadName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      20,
                                      min: 17.5,
                                      max: 23,
                                    ),
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.4,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDBEAFE),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  badgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      11.5,
                                      min: 10.5,
                                      max: 12.5,
                                    ),
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1D4ED8),
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: phone.isNotEmpty ? onPhoneTap : null,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.call_outlined,
                                  size: 14.5,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    phone.isNotEmpty ? phone : 'No phone',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(
                                        13.5,
                                        min: 12.5,
                                        max: 15,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _HeaderActionButton(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        backgroundColor: AppColors.surface,
                        borderColor: const Color(0xFFE2E8F0),
                        foregroundColor: AppColors.textPrimary,
                        onTap: onEditTap,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeaderActionButton(
                        icon: Icons.delete_outline_rounded,
                        label: isDeleting ? 'Deleting...' : 'Delete',
                        backgroundColor: const Color(0xFFDC2626),
                        borderColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        onTap: isDeleting ? null : onDeleteTap,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeaderActionButton(
                        icon: Icons.cancel_outlined,
                        label: 'Cancel',
                        backgroundColor: const Color(0xFFFFF7ED),
                        borderColor: const Color(0xFFFED7AA),
                        foregroundColor: const Color(0xFFC2410C),
                        onTap: onCancelTap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE9EDF5)),
          Row(
            children: [
              _TabItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                selected: activeTab == LeadDetailTab.profile,
                activeColor: _activeTabColor,
                onTap: () => onTabSelected(LeadDetailTab.profile),
              ),
              _TabItem(
                icon: Icons.access_time_rounded,
                label: 'Timeline',
                selected: activeTab == LeadDetailTab.timeline,
                activeColor: _activeTabColor,
                onTap: () => onTabSelected(LeadDetailTab.timeline),
              ),
              _TabItem(
                icon: Icons.folder_outlined,
                label: 'Documents',
                selected: activeTab == LeadDetailTab.documents,
                activeColor: _activeTabColor,
                onTap: () => onTabSelected(LeadDetailTab.documents),
              ),
              _TabItem(
                icon: Icons.check_box_outlined,
                label: 'Tasks',
                selected: activeTab == LeadDetailTab.tasks,
                activeColor: _activeTabColor,
                badgeCount: taskCount,
                onTap: () => onTabSelected(LeadDetailTab.tasks),
              ),
              _TabItem(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Chat',
                selected: activeTab == LeadDetailTab.chat,
                activeColor: _activeTabColor,
                onTap: () => onTabSelected(LeadDetailTab.chat),
              ),
            ],
          ),
          const Divider(height: 1, color: Color(0xFFE5EAF2)),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(11);

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          height: Responsive.r(42, min: 38, max: 46),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foregroundColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Responsive.sp(13, min: 12, max: 14.5),
                    fontWeight: FontWeight.w700,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : const Color(0xFF475569);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(icon, size: 20, color: color),
                      if (badgeCount > 0)
                        Positioned(
                          top: -6,
                          right: -13,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE0E7FF),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$badgeCount',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4338CA),
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 2.5,
                color: selected ? activeColor : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
