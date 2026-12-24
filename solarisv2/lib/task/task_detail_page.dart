import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/tactile_scale.dart';
import 'task_detail_model.dart';
import 'task_detail_viewmodel.dart';
import 'task_model.dart';
import 'task_process_flow_model.dart';
import 'task_viewmodel.dart';

/// Task update page opened when tapping any task item from [TaskPage].
class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({
    super.key,
    required this.task,
    required this.taskViewModel,
  });

  final TaskItem task;
  final TaskViewModel taskViewModel;

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  static const Color _pageBackground = Color(0xFFF5F8FC);
  static const Color _accentSteelBlue = Color(0xFF2E6A9E);
  static const Color _softBorder = Color(0xFFE1E8F0);
  static const Color _saveIdleBg = Color(0xFFBFDBFE);
  static const Color _saveIdleText = Color(0xFF1E446D);

  late final TaskDetailViewModel _viewModel;
  late final TextEditingController _commentsController;
  final TextEditingController _remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = TaskDetailViewModel(
      task: widget.task,
      taskViewModel: widget.taskViewModel,
    );
    _commentsController = TextEditingController(
      text: _viewModel.initialComments,
    );
  }

  @override
  void dispose() {
    _commentsController.dispose();
    _remarksController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    final ok = await _viewModel.save();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop('Task updated');
    }
  }

  void _showHistorySheet() {
    HapticFeedback.selectionClick();
    final entries = _viewModel.historyEntries;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Text(
                  'Task history',
                  style: TextStyle(
                    fontSize: Responsive.sp(17, min: 15.5, max: 19),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No history recorded yet.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  ...entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              color: entry.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entry.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.048, min: 16, max: 22);

    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailHeader(
                          title: _viewModel.task.taskName,
                          subtitle: _viewModel.task.leadName,
                          onBack: () => Navigator.of(context).pop(),
                          onHistoryTap: _showHistorySheet,
                        ),
                        const SizedBox(height: 22),
                        _StatusSection(
                          statuses: _viewModel.visibleStatuses,
                          selectedStatus: _viewModel.selectedStatus,
                          summaryText: _viewModel.statusSummaryText,
                          hasExtraStatuses: _viewModel.hasExtraStatuses,
                          showAllStatuses: _viewModel.showAllStatuses,
                          extraStatusCount: _viewModel.extraStatusCount,
                          onStatusSelected: (option) {
                            HapticFeedback.selectionClick();
                            _viewModel.selectStatus(option);
                          },
                          onToggleMore: () {
                            HapticFeedback.selectionClick();
                            _viewModel.toggleShowAllStatuses();
                          },
                        ),
                        if (_viewModel.isLoadingFlow ||
                            _viewModel.processFlow != null) ...[
                          const SizedBox(height: 16),
                          _ProcessFlowSection(
                            isLoading: _viewModel.isLoadingFlow,
                            processFlow: _viewModel.processFlow,
                            selectedEventOptions:
                                _viewModel.selectedEventOptions,
                            customFieldValues: _viewModel.customFieldValues,
                            onSelectEventOption: (fieldId, optId, label) {
                              HapticFeedback.selectionClick();
                              _viewModel.selectEventOption(
                                fieldId,
                                optId,
                                label: label,
                              );
                            },
                            onCustomFieldChanged: _viewModel.setCustomFieldValue,
                          ),
                        ],
                        const SizedBox(height: 20),
                        _CommentsCard(
                          expanded: _viewModel.showCommentsSection,
                          commentsController: _commentsController,
                          remarksController: _remarksController,
                          onToggleExpanded: () {
                            HapticFeedback.selectionClick();
                            _viewModel.toggleCommentsSection();
                          },
                          onCommentsChanged: _viewModel.setComments,
                          onRemarksChanged: _viewModel.setRemarks,
                        ),
                        if (_viewModel.errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _viewModel.errorMessage!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                _BottomActionBar(
                  hPad: hPad,
                  canSave: _viewModel.canSave,
                  isSaving: _viewModel.isSaving,
                  saveIdleBg: _saveIdleBg,
                  saveIdleText: _saveIdleText,
                  borderColor: _softBorder,
                  onCancel: () => Navigator.of(context).pop(),
                  onSave: _handleSave,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onHistoryTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onHistoryTap;

  @override
  Widget build(BuildContext context) {
    final buttonSize = Responsive.r(44, min: 40, max: 48);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _CircleActionButton(
          size: buttonSize,
          icon: CupertinoIcons.back,
          iconColor: const Color(0xFF1E3A5F),
          iconSize: 18,
          onTap: onBack,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(20, min: 18, max: 23),
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(12.5, min: 11.5, max: 14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2E6A9E),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _CircleActionButton(
          size: buttonSize,
          icon: Icons.history_rounded,
          iconColor: const Color(0xFF2E6A9E),
          iconSize: 20,
          onTap: onHistoryTap,
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.size,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    required this.onTap,
  });

  final double size;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactileScale(
      onTap: onTap,
      enableHaptic: true,
      pressedScale: 0.92,
      borderRadius: BorderRadius.circular(size),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5ECF3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  const _StatusSection({
    required this.statuses,
    required this.selectedStatus,
    required this.summaryText,
    required this.hasExtraStatuses,
    required this.showAllStatuses,
    required this.extraStatusCount,
    required this.onStatusSelected,
    required this.onToggleMore,
  });

  final List<TaskStatusOption> statuses;
  final TaskStatusOption? selectedStatus;
  final String summaryText;
  final bool hasExtraStatuses;
  final bool showAllStatuses;
  final int extraStatusCount;
  final ValueChanged<TaskStatusOption> onStatusSelected;
  final VoidCallback onToggleMore;

  @override
  Widget build(BuildContext context) {
    const double spacing = 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Status',
              style: TextStyle(
                fontSize: Responsive.sp(14, min: 13, max: 15.5),
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              summaryText,
              style: TextStyle(
                fontSize: Responsive.sp(13, min: 12, max: 14),
                fontWeight: FontWeight.w600,
                color: selectedStatus?.color ?? _TaskDetailPageState._accentSteelBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - (spacing * 2)) / 3;

            return Wrap(
              spacing: spacing,
              runSpacing: 10,
              children: [
                ...statuses.map((status) {
                  final isSelected =
                      selectedStatus?.label.toLowerCase() ==
                      status.label.toLowerCase();
                  return SizedBox(
                    width: itemWidth,
                    child: _StatusOptionChip(
                      option: status,
                      isSelected: isSelected,
                      onTap: () => onStatusSelected(status),
                    ),
                  );
                }),
                if (hasExtraStatuses)
                  SizedBox(
                    width: itemWidth,
                    child: _MoreStatusesButton(
                      label: showAllStatuses
                          ? 'Show less'
                          : '+$extraStatusCount More',
                      onTap: onToggleMore,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatusOptionChip extends StatelessWidget {
  const _StatusOptionChip({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final TaskStatusOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(11);

    return TactileScale(
      onTap: onTap,
      pressedScale: 0.95,
      borderRadius: radius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9.5),
        decoration: BoxDecoration(
          color: isSelected
              ? option.color.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: radius,
          border: Border.all(
            color: isSelected ? option.color : const Color(0xFFE0E7EF),
            width: isSelected ? 1.3 : 1,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: option.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
                  fontWeight: FontWeight.w700,
                  color: isSelected ? option.color : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessFlowSection extends StatelessWidget {
  const _ProcessFlowSection({
    required this.isLoading,
    required this.processFlow,
    required this.selectedEventOptions,
    required this.customFieldValues,
    required this.onSelectEventOption,
    required this.onCustomFieldChanged,
  });

  final bool isLoading;
  final TaskProcessFlowResponse? processFlow;
  final Map<int, int> selectedEventOptions;
  final Map<int, String> customFieldValues;
  final void Function(int fieldId, int optionId, String label)
  onSelectEventOption;
  final void Function(int fieldId, String value) onCustomFieldChanged;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5EAF2)),
        ),
        child: const Row(
          children: [
            CupertinoActivityIndicator(radius: 9),
            SizedBox(width: 10),
            Text(
              'Loading next task flow...',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      );
    }

    final pf = processFlow;
    if (pf == null) return const SizedBox.shrink();

    final eventFields = pf.customFields
        .where((f) => f.isEvent && f.options.isNotEmpty)
        .toList();
    final entryFields = pf.customFields
        .where((f) => f.isDataEntry || f.isViewOnly)
        .toList();

    if (eventFields.isEmpty &&
        entryFields.isEmpty &&
        pf.documents.isEmpty &&
        pf.nextTasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pf.requiresEventSelection && eventFields.isNotEmpty)
          _flowCard(
            title: 'Select event option',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: eventFields.map((field) {
                final selectedId = selectedEventOptions[field.customFieldId];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${field.customFieldName}${field.isMandatory ? ' *' : ''}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: field.options.map((opt) {
                          final active = selectedId == opt.optionId;
                          return ChoiceChip(
                            label: Text(opt.optionLabel),
                            selected: active,
                            onSelected: (_) => onSelectEventOption(
                              field.customFieldId,
                              opt.optionId,
                              opt.optionLabel,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        if (!pf.requiresEventSelection && entryFields.isNotEmpty) ...[
          _flowCard(
            title: 'Flow fields',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entryFields.map((field) {
                final val =
                    customFieldValues[field.customFieldId] ??
                    field.optionName ??
                    '';
                final readOnly = field.isViewOnly && !field.isDataEntry;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: field.options.isNotEmpty && !readOnly
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${field.customFieldName}${field.isMandatory ? ' *' : ''}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: field.options.map((opt) {
                                final active = val == opt.optionLabel;
                                return ChoiceChip(
                                  label: Text(opt.optionLabel),
                                  selected: active,
                                  onSelected: (_) => onCustomFieldChanged(
                                    field.customFieldId,
                                    opt.optionLabel,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        )
                      : TextFormField(
                          initialValue: val,
                          readOnly: readOnly,
                          onChanged: (v) =>
                              onCustomFieldChanged(field.customFieldId, v),
                          decoration: InputDecoration(
                            labelText:
                                '${field.customFieldName}${field.isMandatory ? ' *' : ''}',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!pf.requiresEventSelection && pf.documents.isNotEmpty) ...[
          _flowCard(
            title: 'Documents',
            child: Column(
              children: pf.documents.map((doc) {
                final hasFile =
                    doc.documentPath != null && doc.documentPath!.isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        hasFile
                            ? CupertinoIcons.doc_checkmark_fill
                            : CupertinoIcons.doc,
                        size: 16,
                        color: hasFile
                            ? const Color(0xFF15803D)
                            : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${doc.documentName}${doc.isMandatory ? ' *' : ''}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      Text(
                        hasFile
                            ? (doc.uploadedFileName ?? 'Uploaded')
                            : (doc.isMandatory ? 'Required' : 'Optional'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: hasFile
                              ? const Color(0xFF15803D)
                              : (doc.isMandatory
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!pf.requiresEventSelection && pf.nextTasks.isNotEmpty)
          _flowCard(
            title: 'Next tasks',
            child: Column(
              children: pf.nextTasks.map((nt) {
                final meta = [
                  if (nt.branchName?.isNotEmpty == true) nt.branchName!,
                  if (nt.departmentName?.isNotEmpty == true) nt.departmentName!,
                  if (nt.showUser && nt.userName?.isNotEmpty == true)
                    nt.userName!,
                ].join(' • ');
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      const Icon(
                        CupertinoIcons.arrow_turn_down_right,
                        size: 15,
                        color: Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nt.taskName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            if (meta.isNotEmpty)
                              Text(
                                meta,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _flowCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MoreStatusesButton extends StatelessWidget {
  const _MoreStatusesButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(11);

    return TactileScale(
      onTap: onTap,
      pressedScale: 0.95,
      borderRadius: radius,
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: const Color(0xFF7FA6C7),
          radius: 11,
          strokeWidth: 1.2,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9.5),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: Responsive.sp(11.5, min: 10.5, max: 13),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2E6A9E),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);

    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const dashWidth = 5.0;
    const dashSpace = 3.5;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _CommentsCard extends StatelessWidget {
  const _CommentsCard({
    required this.expanded,
    required this.commentsController,
    required this.remarksController,
    required this.onToggleExpanded,
    required this.onCommentsChanged,
    required this.onRemarksChanged,
  });

  final bool expanded;
  final TextEditingController commentsController;
  final TextEditingController remarksController;
  final VoidCallback onToggleExpanded;
  final ValueChanged<String> onCommentsChanged;
  final ValueChanged<String> onRemarksChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.r(16, min: 14, max: 20)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Comments & remarks',
                style: TextStyle(
                  fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2E6A9E),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onToggleExpanded,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    expanded ? 'Hide' : 'Show',
                    style: TextStyle(
                      fontSize: Responsive.sp(13, min: 12, max: 14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E6A9E),
                    ),
                  ),
                ),
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            firstCurve: Curves.easeOutCubic,
            secondCurve: Curves.easeInCubic,
            crossFadeState:
                expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LabeledTextArea(
                    label: 'Comments',
                    hint: 'Enter notes here...',
                    controller: commentsController,
                    onChanged: onCommentsChanged,
                  ),
                  const SizedBox(height: 16),
                  _LabeledTextArea(
                    label: 'Remarks / Feedback',
                    hint: 'Enter remarks here...',
                    controller: remarksController,
                    onChanged: onRemarksChanged,
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _LabeledTextArea extends StatelessWidget {
  const _LabeledTextArea({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.sp(13, min: 12, max: 14.5),
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          minLines: 3,
          maxLines: 5,
          style: TextStyle(
            fontSize: Responsive.sp(14, min: 13, max: 15),
            color: AppColors.textPrimary,
            height: 1.4,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: Responsive.sp(14, min: 13, max: 15),
              color: const Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF2E6A9E),
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.hPad,
    required this.canSave,
    required this.isSaving,
    required this.saveIdleBg,
    required this.saveIdleText,
    required this.borderColor,
    required this.onCancel,
    required this.onSave,
  });

  final double hPad;
  final bool canSave;
  final bool isSaving;
  final Color saveIdleBg;
  final Color saveIdleText;
  final Color borderColor;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final buttonHeight = Responsive.r(50, min: 46, max: 54);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: _TaskDetailPageState._pageBackground.withValues(alpha: 0.92),
          padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 14),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: buttonHeight,
                  child: OutlinedButton(
                    onPressed: isSaving ? null : onCancel,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(color: borderColor),
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: Responsive.sp(15, min: 14, max: 16),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: buttonHeight,
                  child: FilledButton(
                    onPressed: canSave ? onSave : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      disabledBackgroundColor: saveIdleBg,
                      foregroundColor: Colors.white,
                      disabledForegroundColor: saveIdleText,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: isSaving
                        ? const CupertinoActivityIndicator(
                            color: Colors.white,
                            radius: 10,
                          )
                        : Text(
                            'Save',
                            style: TextStyle(
                              fontSize: Responsive.sp(15, min: 14, max: 16),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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
