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
    final hPad = Responsive.w(0.04, min: 12, max: 18);
    final avatarSize = Responsive.r(38, min: 34, max: 42);

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad * 0.6, 8, hPad * 0.5, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: onCancelTap,
                  tooltip: 'Back',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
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
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    avatarInitial,
                    style: TextStyle(
                      fontSize: Responsive.sp(17, min: 15, max: 19),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          leadName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(17.5, min: 15.5, max: 20),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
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
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badgeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4338CA),
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More actions',
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEditTap();
                    } else if (value == 'phone') {
                      onPhoneTap();
                    } else if (value == 'delete' && !isDeleting) {
                      onDeleteTap();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 10),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    if (phone.isNotEmpty)
                      const PopupMenuItem<String>(
                        value: 'phone',
                        child: Row(
                          children: [
                            Icon(Icons.call_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Copy phone'),
                          ],
                        ),
                      ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      enabled: !isDeleting,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Color(0xFFDC2626),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isDeleting ? 'Deleting...' : 'Delete',
                            style: const TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE9EDF5)),
          Padding(
            padding: EdgeInsets.fromLTRB(hPad * 0.7, 6, hPad * 0.7, 8),
            child: Row(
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
          ),
          const Divider(height: 1, color: Color(0xFFE5EAF2)),
        ],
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
    final radius = BorderRadius.circular(12);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFF4EC) : Colors.transparent,
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? const Color(0xFFFED7AA)
                    : Colors.transparent,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, size: 19, color: color),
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
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
