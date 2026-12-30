import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../follow_up/follow_up_page.dart';
import '../theme/app_theme.dart';
import '../theme/app_transitions.dart';
import '../theme/responsive.dart';
import '../widgets/calendar_dropdown.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/solaris_app_bar.dart';
import 'create_task_page.dart';
import 'task_detail_page.dart';
import 'task_form_page.dart';
import 'task_model.dart';
import 'task_viewmodel.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => TaskPageState();
}

class TaskPageState extends State<TaskPage> {
  final TaskViewModel _viewModel = TaskViewModel();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void refreshTasks() {
    _viewModel.loadTasks(refresh: true);
  }

  Future<void> openCreateTask() async {
    final result = await Navigator.of(context).push<String>(
      SlideUpRoute<String>(
        builder: (_) => CreateTaskPage(taskViewModel: _viewModel),
      ),
    );
    if (result != null && mounted) {
      _showMessage(result);
    }
  }

  @override
  void initState() {
    super.initState();
    _viewModel.loadTasks();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openDateMenu(BuildContext anchorContext) async {
    HapticFeedback.selectionClick();
    final box = anchorContext.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(anchorContext).context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final bottomRight = box.localToGlobal(
      box.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    final right = (overlay.size.width - bottomRight.dx).clamp(
      0.0,
      overlay.size.width,
    );
    final left = bottomRight.dx.clamp(0.0, overlay.size.width);

    final picked = await showMenu<String>(
      context: anchorContext,
      position: RelativeRect.fromLTRB(left, bottomRight.dy + 4, right, 0),
      color: AppColors.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      items: const [
        PopupMenuItem(value: 'all', height: 40, child: Text('All dates')),
        PopupMenuItem(value: 'today', height: 40, child: Text('Today')),
        PopupMenuItem(value: 'week', height: 40, child: Text('This week')),
        PopupMenuItem(value: 'custom', height: 40, child: Text('Pick date...')),
      ],
    );

    if (!mounted || picked == null) return;
    switch (picked) {
      case 'all':
        _viewModel.setDateFilter(TaskDateFilter.allDates);
      case 'today':
        _viewModel.setDateFilter(TaskDateFilter.today);
      case 'week':
        _viewModel.setDateFilter(TaskDateFilter.thisWeek);
      case 'custom':
        final date = await showCalendarDropdown(
          context: context,
          initialDate: _viewModel.customDate,
        );
        if (date != null && mounted) {
          _viewModel.setDateFilter(TaskDateFilter.custom, customDate: date);
        }
    }
  }

  Future<void> _openTaskActionsSheet(TaskItem item) async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.leadName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    _StatusPill(label: item.statusName, color: item.statusColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.taskName,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (item.toUserName.isNotEmpty ||
                    item.taskStartDateDisplay.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      if (item.toUserName.isNotEmpty)
                        _MetaChip(
                          icon: CupertinoIcons.person,
                          label: item.toUserName,
                        ),
                      if (item.taskStartDateDisplay.isNotEmpty)
                        _MetaChip(
                          icon: CupertinoIcons.calendar,
                          label: formatDateDmyFromString(
                            item.taskStartDateDisplay,
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (item.leadId != null) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetCtx);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FollowUpPage(
                                  leadName: item.leadName,
                                  initialStatus: item.statusName,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(CupertinoIcons.calendar_badge_plus, size: 16),
                          label: const Text('Follow-up'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primaryBorder),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          _openTaskFormSheet(existing: item);
                        },
                        icon: const Icon(CupertinoIcons.pencil, size: 16),
                        label: const Text('Edit'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () async {
                        Navigator.pop(sheetCtx);
                        await _confirmDelete(item);
                      },
                      icon: const Icon(
                        CupertinoIcons.trash,
                        color: Color(0xFFEF4444),
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFEF4444,
                        ).withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(TaskItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('Delete "${item.taskName}" for ${item.leadName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final err = await _viewModel.deleteTask(item.id);
    if (err != null) {
      _showMessage(err);
    } else {
      _showMessage('Task deleted');
    }
  }

  Future<void> _openTaskDetail(TaskItem item) async {
    HapticFeedback.selectionClick();
    final result = await Navigator.of(context).push<String>(
      CupertinoPageRoute<String>(
        builder: (_) => TaskDetailPage(
          task: item,
          taskViewModel: _viewModel,
        ),
      ),
    );
    if (result != null && mounted) {
      _showMessage(result);
    }
  }

  Future<void> _openTaskFormSheet({TaskItem? existing}) async {
    final result = await Navigator.of(context).push<String>(
      SlideUpRoute<String>(
        builder: (_) => TaskFormPage(viewModel: _viewModel, existing: existing),
      ),
    );
    if (result != null && mounted) {
      _showMessage(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.028, min: 10, max: 14);

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final tasks = _viewModel.filteredTasks;

        return ColoredBox(
          color: AppColors.surface,
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TasksHeader(
                  hPad: hPad,
                  taskCount: tasks.length,
                  controller: _searchController,
                  searchQuery: _viewModel.searchQuery,
                  statuses: _viewModel.availableStatuses,
                  statusFilter: _viewModel.statusFilter,
                  hasDateFilter:
                      _viewModel.dateFilter != TaskDateFilter.allDates,
                  onSearchChanged: _viewModel.setSearchQuery,
                  onClearSearch: () {
                    _searchController.clear();
                    _viewModel.setSearchQuery('');
                  },
                  onDateTap: _openDateMenu,
                  onStatusSelected: (status) {
                    HapticFeedback.selectionClick();
                    _viewModel.setStatusFilter(status);
                  },
                ),
                Expanded(child: _buildBody(tasks, hPad)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(List<TaskItem> tasks, double hPad) {
    if (_viewModel.isLoading && tasks.isEmpty) {
      return _TaskListSkeleton(hPad: hPad);
    }

    if (_viewModel.errorMessage != null && tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad * 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                CupertinoIcons.wifi_exclamationmark,
                size: 38,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                _viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Responsive.sp(14, min: 13, max: 15.5),
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => _viewModel.loadTasks(refresh: true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (tasks.isEmpty) {
      return RefreshIndicator.adaptive(
        color: AppColors.primary,
        onRefresh: () => _viewModel.loadTasks(refresh: true),
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          children: [
            SizedBox(height: Responsive.h(0.18, min: 100, max: 160)),
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.checkmark_circle,
                    size: 42,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No tasks found',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final bottomPad =
        Responsive.h(0.10, min: 78, max: 96) + Responsive.safeBottom;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final borderColor = AppColors.border.withValues(alpha: 0.75);

    return ColoredBox(
      color: const Color(0xFFF7F8FC),
      child: SizedBox(
        width: screenWidth,
        child: RefreshIndicator.adaptive(
        color: AppColors.primary,
        onRefresh: () => _viewModel.loadTasks(refresh: true),
        child: RawScrollbar(
          controller: _scrollController,
          interactive: true,
          thumbVisibility: false,
          thickness: 3.5,
          minThumbLength: 38,
          radius: const Radius.circular(4),
          fadeDuration: const Duration(milliseconds: 280),
          timeToFade: const Duration(milliseconds: 800),
          thumbColor: AppColors.textPrimary.withValues(alpha: 0.26),
          padding: EdgeInsets.only(right: 3, top: 8, bottom: bottomPad),
          child: CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(bottom: bottomPad),
                sliver: DecoratedSliver(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: borderColor),
                    ),
                  ),
                  sliver: SliverList.separated(
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      thickness: 1,
                      color: borderColor,
                    ),
                    itemBuilder: (context, index) {
                      final item = tasks[index];
                      return _TaskRow(
                        item: item,
                        onTap: () => _openTaskDetail(item),
                        onLongPress: () => _openTaskActionsSheet(item),
                      );
                    },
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

class _TasksHeader extends StatelessWidget {
  const _TasksHeader({
    required this.hPad,
    required this.taskCount,
    required this.controller,
    required this.searchQuery,
    required this.statuses,
    required this.statusFilter,
    required this.hasDateFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onDateTap,
    required this.onStatusSelected,
  });

  final double hPad;
  final int taskCount;
  final TextEditingController controller;
  final String searchQuery;
  final List<String> statuses;
  final String statusFilter;
  final bool hasDateFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<BuildContext> onDateTap;
  final ValueChanged<String> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final controlHeight = Responsive.w(0.112, min: 42, max: 48);

    return SolarisAppBar(
      title: 'Tasks',
      count: taskCount,
      horizontalPadding: hPad,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: controlHeight,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: controller,
                      onChanged: onSearchChanged,
                      style: TextStyle(
                        fontSize: Responsive.sp(14, min: 13, max: 15.5),
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search task or lead',
                        hintStyle: TextStyle(
                          fontSize: Responsive.sp(14, min: 13, max: 15.5),
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          CupertinoIcons.search,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  CupertinoIcons.clear_circled_solid,
                                  size: 17,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: onClearSearch,
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Builder(
                  builder: (anchorCtx) => InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onDateTap(anchorCtx),
                    child: Container(
                      width: controlHeight,
                      height: controlHeight,
                      decoration: BoxDecoration(
                        color: hasDateFilter
                            ? AppColors.primary
                            : const Color(0xFFE8EAFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.filter_list_rounded,
                        color: hasDateFilter
                            ? Colors.white
                            : const Color(0xFF4F46E5),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Row(
              children: statuses.map((status) {
                final selected =
                    statusFilter.toLowerCase() == status.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onStatusSelected(status),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.border.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.item,
    required this.onTap,
    this.onLongPress,
  });

  final TaskItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const List<Color> _avatarPalette = [
    Color(0xFF4F46E5),
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFFEA580C),
    Color(0xFF7C3AED),
    Color(0xFF0284C7),
  ];

  Color _avatarColor(TaskItem task) {
    final seed = task.id != 0 ? task.id : task.leadName.hashCode;
    return _avatarPalette[seed.abs() % _avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = item.statusColor;
    final avatarColor = _avatarColor(item);
    final dateText = item.taskStartDateDisplay.isNotEmpty
        ? formatDateDmyFromString(item.taskStartDateDisplay)
        : '';
    final subtitle = dateText.isNotEmpty
        ? '${item.taskName} • $dateText'
        : item.taskName;
    final avatarSize = Responsive.r(42, min: 36, max: 46);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.r(14, min: 11, max: 18),
          vertical: Responsive.r(12, min: 10, max: 14),
        ),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  color: avatarColor.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  CupertinoIcons.checkmark_square,
                  size: Responsive.r(19, min: 17, max: 21),
                  color: avatarColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.leadName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Responsive.sp(15.5, min: 14.5, max: 17),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.25,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Responsive.sp(13, min: 12, max: 14.5),
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(label: item.statusName, color: statusColor),
              const SizedBox(width: 6),
              const Icon(
                CupertinoIcons.chevron_down,
                size: 13,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pillWidth = Responsive.r(88, min: 76, max: 100);
    if (label.trim().isEmpty) {
      return SizedBox(width: pillWidth);
    }
    return Container(
      width: pillWidth,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: Responsive.sp(11.5, min: 10.5, max: 12.5),
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _TaskListSkeleton extends StatelessWidget {
  const _TaskListSkeleton({required this.hPad});

  final double hPad;

  @override
  Widget build(BuildContext context) {
    final borderColor = AppColors.border.withValues(alpha: 0.75);
    return ColoredBox(
      color: const Color(0xFFF7F8FC),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: CustomScrollView(
          physics: const NeverScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: Responsive.h(0.10, min: 78, max: 96),
              ),
              sliver: DecoratedSliver(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.symmetric(
                    horizontal: BorderSide(color: borderColor),
                  ),
                ),
                sliver: SliverList.separated(
                  itemCount: 8,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, thickness: 1, color: borderColor),
                  itemBuilder: (_, _) => const _TaskRowSkeleton(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskRowSkeleton extends StatelessWidget {
  const _TaskRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SkeletonBox(width: 42, height: 42, borderRadius: 21),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(width: 120, height: 15, borderRadius: 6),
                SizedBox(height: 7),
                SkeletonBox(width: 148, height: 12, borderRadius: 6),
              ],
            ),
          ),
          SizedBox(width: 8),
          SkeletonBox(width: 72, height: 24, borderRadius: 10),
        ],
      ),
    );
  }
}
