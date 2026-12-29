import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../task/task_model.dart';
import '../../theme/app_theme.dart';
import '../../theme/responsive.dart';
import '../../widgets/calendar_dropdown.dart';
import '../detailed_page_model.dart';
import 'lead_empty_tab_card.dart';

/// Tasks tab showing a searchable bar, follow-up dropdown filter, and task list.
class LeadTasksTab extends StatefulWidget {
  const LeadTasksTab({
    super.key,
    required this.tasks,
    required this.totalTaskCount,
    required this.followUpCount,
    required this.notFollowUpCount,
    required this.searchQuery,
    required this.selectedFilter,
    required this.isLoading,
    required this.onSearchChanged,
    required this.onFilterChanged,
    required this.onTaskTap,
  });

  final List<TaskItem> tasks;
  final int totalTaskCount;
  final int followUpCount;
  final int notFollowUpCount;
  final String searchQuery;
  final LeadTaskFollowUpFilter selectedFilter;
  final bool isLoading;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<LeadTaskFollowUpFilter> onFilterChanged;
  final ValueChanged<TaskItem> onTaskTap;

  @override
  State<LeadTasksTab> createState() => _LeadTasksTabState();
}

class _LeadTasksTabState extends State<LeadTasksTab> {
  static const Color _orangeAccent = Color(0xFFD95D1E);
  static const Color _orangeSoftBg = Color(0xFFFFF3EB);
  static const Color _orangeGlow = Color(0xFFFDE6D2);

  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchQuery,
  );
  final LayerLink _dropdownLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;

  @override
  void didUpdateWidget(covariant LeadTasksTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
    if (_isDropdownOpen) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  @override
  void deactivate() {
    _removeOverlay(notify: false);
    super.deactivate();
  }

  @override
  void dispose() {
    _removeOverlay(notify: false);
    _searchController.dispose();
    super.dispose();
  }

  String _labelForFilter(LeadTaskFollowUpFilter filter) {
    return switch (filter) {
      LeadTaskFollowUpFilter.all => 'All',
      LeadTaskFollowUpFilter.notFollowUp =>
        'Not Follow-up (${widget.notFollowUpCount})',
      LeadTaskFollowUpFilter.followUp => 'Follow-up (${widget.followUpCount})',
    };
  }

  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _removeOverlay();
    } else {
      _openOverlay();
    }
  }

  void _openOverlay() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox?;
    final menuWidth = ((renderBox?.size.width ?? 320) * 0.56).clamp(
      176.0,
      230.0,
    );

    _overlayEntry = OverlayEntry(
      builder: (_) => _FilterDropdownOverlay(
        link: _dropdownLink,
        menuWidth: menuWidth,
        selectedFilter: widget.selectedFilter,
        labelBuilder: _labelForFilter,
        onSelected: (filter) {
          widget.onFilterChanged(filter);
          _removeOverlay();
        },
        onDismiss: _removeOverlay,
      ),
    );

    overlay.insert(_overlayEntry!);
    setState(() => _isDropdownOpen = true);
  }

  void _removeOverlay({bool notify = true}) {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (!_isDropdownOpen) return;
    _isDropdownOpen = false;
    if (notify && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5EAF2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: TextField(
                    controller: _searchController,
                    onChanged: widget.onSearchChanged,
                    style: TextStyle(
                      fontSize: Responsive.sp(13, min: 12, max: 14.5),
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search assigned user, status',
                      hintStyle: TextStyle(
                        fontSize: Responsive.sp(12.5, min: 11.5, max: 13.5),
                        color: const Color(0xFF94A3B8),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      suffixIcon: widget.searchQuery.isNotEmpty
                          ? IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                widget.onSearchChanged('');
                              },
                            )
                          : null,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _orangeAccent,
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CompositedTransformTarget(
                link: _dropdownLink,
                child: GestureDetector(
                  onTap: _toggleDropdown,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 42,
                    constraints: const BoxConstraints(maxWidth: 168),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _isDropdownOpen ||
                                widget.selectedFilter !=
                                    LeadTaskFollowUpFilter.all
                            ? _orangeAccent
                            : const Color(0xFFDCE3EC),
                        width: _isDropdownOpen ? 1.4 : 1,
                      ),
                      boxShadow: _isDropdownOpen
                          ? [
                              BoxShadow(
                                color: _orangeGlow.withValues(alpha: 0.9),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _labelForFilter(widget.selectedFilter),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _isDropdownOpen
                              ? Icons.arrow_drop_up_rounded
                              : Icons.arrow_drop_down_rounded,
                          size: 20,
                          color: _isDropdownOpen
                              ? _orangeAccent
                              : const Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (widget.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CupertinoActivityIndicator()),
          )
        else if (widget.totalTaskCount == 0)
          const LeadEmptyTabCard(
            icon: Icons.check_box_outlined,
            title: 'No tasks for this lead',
            subtitle: 'Tasks assigned to this lead will appear here.',
          )
        else if (widget.tasks.isEmpty)
          const LeadEmptyTabCard(
            icon: Icons.search_off_rounded,
            title: 'No matching tasks',
            subtitle: 'Try another user, status, or change the filter.',
          )
        else
          ...widget.tasks.map((task) => _LeadTaskCard(
                task: task,
                onTap: () => widget.onTaskTap(task),
                followUpBg: _orangeSoftBg,
                followUpFg: _orangeAccent,
              )),
      ],
    );
  }
}

class _FilterDropdownOverlay extends StatefulWidget {
  const _FilterDropdownOverlay({
    required this.link,
    required this.menuWidth,
    required this.selectedFilter,
    required this.labelBuilder,
    required this.onSelected,
    required this.onDismiss,
  });

  final LayerLink link;
  final double menuWidth;
  final LeadTaskFollowUpFilter selectedFilter;
  final String Function(LeadTaskFollowUpFilter) labelBuilder;
  final ValueChanged<LeadTaskFollowUpFilter> onSelected;
  final VoidCallback onDismiss;

  @override
  State<_FilterDropdownOverlay> createState() => _FilterDropdownOverlayState();
}

class _FilterDropdownOverlayState extends State<_FilterDropdownOverlay> {
  static const Color _orangeAccent = Color(0xFFD95D1E);
  static const Color _orangeSoftBg = Color(0xFFFFF3EB);

  final TextEditingController _optionSearchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _optionSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final options = LeadTaskFollowUpFilter.values.where((filter) {
      if (q.isEmpty) return true;
      return widget.labelBuilder(filter).toLowerCase().contains(q);
    }).toList(growable: false);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: widget.onDismiss,
          ),
        ),
        CompositedTransformFollower(
          link: widget.link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, 6),
          child: Material(
            color: AppColors.surface,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: widget.menuWidth,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                    child: SizedBox(
                      height: 36,
                      child: TextField(
                        controller: _optionSearchController,
                        autofocus: true,
                        onChanged: (value) => setState(() => _query = value),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: _orangeAccent,
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: _orangeAccent,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (options.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(
                        'No options found',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  else
                    ...options.map((filter) {
                      final isSelected = filter == widget.selectedFilter;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => widget.onSelected(filter),
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _orangeSoftBg
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.labelBuilder(filter),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? _orangeAccent
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LeadTaskCard extends StatelessWidget {
  const _LeadTaskCard({
    required this.task,
    required this.onTap,
    required this.followUpBg,
    required this.followUpFg,
  });

  final TaskItem task;
  final VoidCallback onTap;
  final Color followUpBg;
  final Color followUpFg;

  @override
  Widget build(BuildContext context) {
    final dateText = task.taskStartDateDisplay.isNotEmpty
        ? formatDateDmyFromString(task.taskStartDateDisplay)
        : '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5EAF2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.taskName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (task.isFollowUp) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: followUpBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Follow-up',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: followUpFg,
                          ),
                        ),
                      ),
                    ],
                    if (task.statusName.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: task.statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          task.statusName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: task.statusColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (task.toUserName.isNotEmpty) ...[
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          task.toUserName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    if (dateText.isNotEmpty)
                      Text(
                        dateText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
