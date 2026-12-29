import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/calendar_dropdown.dart';
import '../widgets/tactile_scale.dart';
import 'task_model.dart';
import 'task_viewmodel.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({
    super.key,
    required this.viewModel,
    this.existing,
    this.initialLeadId,
    this.initialLeadName,
  });

  final TaskViewModel viewModel;
  final TaskItem? existing;
  final int? initialLeadId;
  final String? initialLeadName;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.existing?.taskName ?? '',
  );
  late final TextEditingController _descCtrl = TextEditingController(
    text: widget.existing?.description ?? '',
  );

  late int? _selectedTaskTypeId = widget.existing?.taskTypeId;
  late int? _selectedLeadId = widget.existing?.leadId ?? widget.initialLeadId;
  late String _selectedLeadName =
      widget.existing?.leadName ?? widget.initialLeadName ?? '';
  int? _selectedEnquiryId;
  String _selectedEnquiryName = '';
  late int? _selectedStatusId = widget.existing?.taskStatusId;
  late String _selectedStatusName = widget.existing?.statusName ?? 'Pending';
  late int? _selectedUserId = widget.existing?.toUserId;
  late String _selectedUserName = widget.existing?.toUserName ?? '';
  late DateTime _selectedDate =
      widget.existing?.parsedStartDate ?? DateTime.now();
  bool _calendarOpen = false;
  String? _formError;

  late final Future<List<TaskDropdownOption>> _taskTypesFuture =
      widget.existing == null
      ? widget.viewModel.fetchDropdown('task_type')
      : Future.value(const <TaskDropdownOption>[]);
  late final Future<List<TaskDropdownOption>> _leadsFuture =
      widget.existing == null
      ? widget.viewModel.fetchLeadOptions()
      : Future.value(const <TaskDropdownOption>[]);
  late final Future<List<TaskDropdownOption>> _enquiryFuture =
      widget.existing == null
      ? widget.viewModel.fetchDropdown('enquiry_for')
      : Future.value(const <TaskDropdownOption>[]);
  late final Future<List<TaskDropdownOption>> _statusesFuture = widget.viewModel
      .fetchDropdown('lead_status');
  late final Future<List<TaskDropdownOption>> _usersFuture = widget.viewModel
      .fetchDropdown('user');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatYmd(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<TaskDropdownOption?> _pickOptionDialog(
    String title,
    List<TaskDropdownOption> options,
  ) {
    HapticFeedback.selectionClick();
    return showDialog<TaskDropdownOption>(
      context: context,
      builder: (dCtx) => SimpleDialog(
        title: Text(title),
        children: options
            .map(
              (o) => SimpleDialogOption(
                onPressed: () => Navigator.pop(dCtx, o),
                child: Text(o.label),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _formError = 'Task name is required');
      return;
    }
    setState(() => _formError = null);

    final existing = widget.existing;
    final err = existing == null
        ? await widget.viewModel.createTask(
            taskName: _nameCtrl.text,
            taskTypeId: _selectedTaskTypeId,
            taskStatusId: _selectedStatusId,
            taskStatusName: _selectedStatusName,
            toUserId: _selectedUserId,
            toUserName: _selectedUserName,
            taskStartDate: _formatYmd(_selectedDate),
            description: _descCtrl.text,
            leadId: _selectedLeadId,
            leadName: _selectedLeadName,
            enquiryForId: _selectedEnquiryId != null
                ? [_selectedEnquiryId!]
                : null,
            enquiryFor: _selectedEnquiryName.isNotEmpty
                ? [_selectedEnquiryName]
                : null,
          )
        : await widget.viewModel.updateTask(
            taskId: existing.id,
            taskName: _nameCtrl.text,
            taskStatusId: _selectedStatusId,
            taskStatusName: _selectedStatusName,
            toUserId: _selectedUserId,
            toUserName: _selectedUserName,
            taskStartDate: _formatYmd(_selectedDate),
            description: _descCtrl.text,
          );
    if (!mounted) return;
    if (err != null) {
      setState(() => _formError = err);
    } else {
      Navigator.pop(context, existing == null ? 'Task created' : 'Task updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCreate = widget.existing == null;
    final hPad = Responsive.w(0.042, min: 14, max: 22);
    final vPad = Responsive.h(0.018, min: 12, max: 20);
    final cardPadH = Responsive.w(0.044, min: 14, max: 20);
    final cardPadV = Responsive.h(0.016, min: 12, max: 18);
    final cardRadius = Responsive.w(0.052, min: 18, max: 22);
    final backSize = Responsive.w(0.095, min: 34, max: 40);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 4),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AppBar(
              backgroundColor: AppColors.surface.withValues(alpha: 0.85),
              elevation: 0,
              centerTitle: true,
              leadingWidth: backSize + hPad + 4,
              leading: Padding(
                padding: EdgeInsets.only(left: hPad),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TactileScale(
                    onTap: () => Navigator.of(context).pop(),
                    enableHaptic: true,
                    pressedScale: 0.92,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: backSize,
                      height: backSize,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        CupertinoIcons.back,
                        color: AppColors.primary,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
              title: Text(
                isCreate ? 'New task' : 'Edit task',
                style: TextStyle(
                  fontSize: Responsive.sp(18.5, min: 17, max: 21),
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: AppColors.textPrimary,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          hPad,
          MediaQuery.paddingOf(context).top + vPad,
          hPad,
          Responsive.safeBottom + vPad * 2,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(cardRadius),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.7),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(cardRadius),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isCreate) ...[
                          FutureBuilder<List<TaskDropdownOption>>(
                            future: _taskTypesFuture,
                            builder: (_, snap) {
                              final options = snap.data ?? const [];
                              if (snap.connectionState ==
                                      ConnectionState.done &&
                                  options.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return Column(
                                children: [
                                  _FormSelectRow(
                                    label: 'Task type',
                                    value: _nameCtrl.text.trim().isEmpty
                                        ? (options.isEmpty
                                              ? 'Loading...'
                                              : 'Select task type')
                                        : _nameCtrl.text.trim(),
                                    isPlaceholder: _nameCtrl.text.trim().isEmpty,
                                    padH: cardPadH,
                                    onTap: options.isEmpty
                                        ? null
                                        : () async {
                                            final picked =
                                                await _pickOptionDialog(
                                                  'Select Task Type',
                                                  options,
                                                );
                                            if (picked != null && mounted) {
                                              setState(() {
                                                _selectedTaskTypeId = picked.id;
                                                _nameCtrl.text = picked.label;
                                              });
                                            }
                                          },
                                  ),
                                  const _FormDivider(),
                                ],
                              );
                            },
                          ),
                        ],
                        _FormTextRow(
                          label: 'Task name',
                          isRequired: true,
                          hint: 'Enter task name',
                          controller: _nameCtrl,
                          padH: cardPadH,
                        ),
                        if (isCreate) ...[
                          const _FormDivider(),
                          FutureBuilder<List<TaskDropdownOption>>(
                            future: _leadsFuture,
                            builder: (_, snap) {
                              final options = snap.data ?? const [];
                              return _FormSelectRow(
                                label: 'Lead',
                                value: _selectedLeadName.isEmpty
                                    ? 'Optional'
                                    : _selectedLeadName,
                                isPlaceholder: _selectedLeadName.isEmpty,
                                padH: cardPadH,
                                onTap: options.isEmpty
                                    ? null
                                    : () async {
                                        final picked = await _pickOptionDialog(
                                          'Select Lead',
                                          options,
                                        );
                                        if (picked != null && mounted) {
                                          setState(() {
                                            _selectedLeadId = picked.id;
                                            _selectedLeadName = picked.label;
                                          });
                                        }
                                      },
                              );
                            },
                          ),
                          const _FormDivider(),
                          FutureBuilder<List<TaskDropdownOption>>(
                            future: _enquiryFuture,
                            builder: (_, snap) {
                              final options = snap.data ?? const [];
                              return _FormSelectRow(
                                label: 'Enquiry for',
                                value: _selectedEnquiryName.isEmpty
                                    ? 'Optional'
                                    : _selectedEnquiryName,
                                isPlaceholder: _selectedEnquiryName.isEmpty,
                                padH: cardPadH,
                                onTap: options.isEmpty
                                    ? null
                                    : () async {
                                        final picked = await _pickOptionDialog(
                                          'Select Enquiry For',
                                          options,
                                        );
                                        if (picked != null && mounted) {
                                          setState(() {
                                            _selectedEnquiryId = picked.id;
                                            _selectedEnquiryName = picked.label;
                                          });
                                        }
                                      },
                              );
                            },
                          ),
                        ],
                        const _FormDivider(),
                        FutureBuilder<List<TaskDropdownOption>>(
                          future: _statusesFuture,
                          builder: (_, snap) {
                            final options = snap.data ?? const [];
                            return _FormSelectRow(
                              label: 'Status',
                              value: _selectedStatusName,
                              isPlaceholder: false,
                              padH: cardPadH,
                              onTap: options.isEmpty
                                  ? null
                                  : () async {
                                      final picked = await _pickOptionDialog(
                                        'Select Status',
                                        options,
                                      );
                                      if (picked != null && mounted) {
                                        setState(() {
                                          _selectedStatusId = picked.id;
                                          _selectedStatusName = picked.label;
                                        });
                                      }
                                    },
                            );
                          },
                        ),
                        const _FormDivider(),
                        FutureBuilder<List<TaskDropdownOption>>(
                          future: _usersFuture,
                          builder: (_, snap) {
                            final options = snap.data ?? const [];
                            return _FormSelectRow(
                              label: 'Assigned to',
                              value: _selectedUserName.isEmpty
                                  ? 'Select staff'
                                  : _selectedUserName,
                              isPlaceholder: _selectedUserName.isEmpty,
                              padH: cardPadH,
                              onTap: options.isEmpty
                                  ? null
                                  : () async {
                                      final picked = await _pickOptionDialog(
                                        'Assign To',
                                        options,
                                      );
                                      if (picked != null && mounted) {
                                        setState(() {
                                          _selectedUserId = picked.id;
                                          _selectedUserName = picked.label;
                                        });
                                      }
                                    },
                            );
                          },
                        ),
                        const _FormDivider(),
                        _FormSelectRow(
                          label: 'Start date',
                          value: formatDateDmy(_selectedDate),
                          isPlaceholder: false,
                          icon: _calendarOpen
                              ? CupertinoIcons.chevron_up
                              : CupertinoIcons.calendar,
                          padH: cardPadH,
                          onTap: () =>
                              setState(() => _calendarOpen = !_calendarOpen),
                        ),
                        InlineCalendarDropdown(
                          expanded: _calendarOpen,
                          initialDate: _selectedDate,
                          margin: EdgeInsets.fromLTRB(
                            cardPadH,
                            0,
                            cardPadH,
                            cardPadV * 0.6,
                          ),
                          onDateSelected: (d) => setState(() {
                            _selectedDate = d;
                            _calendarOpen = false;
                          }),
                          onCancel: () =>
                              setState(() => _calendarOpen = false),
                        ),
                        const _FormDivider(),
                        _FormTextRow(
                          label: 'Description',
                          hint: 'Optional',
                          controller: _descCtrl,
                          padH: cardPadH,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_formError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _formError!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ],
                SizedBox(height: vPad * 1.2),
                ListenableBuilder(
                  listenable: widget.viewModel,
                  builder: (_, _) => SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: widget.viewModel.isSubmitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withValues(
                          alpha: 0.65,
                        ),
                        shape: const StadiumBorder(),
                        minimumSize: const Size.fromHeight(50),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        elevation: 0,
                      ),
                      child: widget.viewModel.isSubmitting
                          ? const CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 10,
                            )
                          : Text(
                              isCreate ? 'Create task' : 'Save changes',
                              style: TextStyle(
                                fontSize: Responsive.sp(
                                  15.5,
                                  min: 14.5,
                                  max: 17,
                                ),
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                                color: Colors.white,
                              ),
                            ),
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

class _FormDivider extends StatelessWidget {
  const _FormDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.surfaceMuted);
  }
}

class _FormTextRow extends StatelessWidget {
  const _FormTextRow({
    required this.label,
    required this.hint,
    required this.controller,
    required this.padH,
    this.isRequired = false,
    this.maxLines = 1,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final double padH;
  final bool isRequired;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              minLines: 1,
              maxLines: maxLines,
              style: TextStyle(
                fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSelectRow extends StatelessWidget {
  const _FormSelectRow({
    required this.label,
    required this.value,
    required this.isPlaceholder,
    required this.padH,
    this.icon = CupertinoIcons.chevron_down,
    this.onTap,
  });

  final String label;
  final String value;
  final bool isPlaceholder;
  final double padH;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: padH, vertical: 10),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.sp(14.5, min: 13.5, max: 16),
                          fontWeight:
                              isPlaceholder ? FontWeight.w400 : FontWeight.w500,
                          color: isPlaceholder
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      icon,
                      size: 13,
                      color: icon == CupertinoIcons.calendar
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
