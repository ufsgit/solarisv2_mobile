import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/calendar_dropdown.dart';
import 'create_task_viewmodel.dart';
import 'task_viewmodel.dart';

/// Create Task screen opened from the Lead Detail Tasks tab floating button.
class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({
    super.key,
    required this.taskViewModel,
    this.leadId,
    this.leadName,
  });

  final TaskViewModel taskViewModel;
  final int? leadId;
  final String? leadName;

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  static const Color _pageBg = Color(0xFFF8FAFC);
  static const Color _primaryBlue = Color(0xFF2563EB);
  static const Color _cardBorder = Color(0xFFEDF2F7);
  static const Color _fieldBg = Color(0xFFF8FAFC);
  static const Color _fieldBorder = Color(0xFFE2E8F0);

  late final CreateTaskViewModel _viewModel;
  final TextEditingController _descController = TextEditingController();
  bool _calendarOpen = false;

  @override
  void initState() {
    super.initState();
    _viewModel = CreateTaskViewModel(
      taskViewModel: widget.taskViewModel,
      leadId: widget.leadId,
      leadName: widget.leadName,
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    _viewModel.setDescription(_descController.text);
    final ok = await _viewModel.submit();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop('Task created');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.w(0.045, min: 16, max: 22);

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Column(
              children: [
                _Header(
                  hPad: hPad,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _FieldCard(
                          label: 'TASK TYPE NAME',
                          isRequired: true,
                          child: _PillDropdown(
                            value: _viewModel.selectedTaskType,
                            options: _viewModel.taskTypes,
                            hint: _viewModel.isLoadingOptions
                                ? 'Loading...'
                                : 'Select Task Type',
                            onChanged: _viewModel.selectTaskType,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FieldCard(
                          label: 'START DATE',
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _calendarOpen = !_calendarOpen,
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _fieldBg,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: _calendarOpen
                                          ? _primaryBlue
                                          : _fieldBorder,
                                      width: _calendarOpen ? 1.3 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _viewModel.formattedStartDate,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18,
                                        color: _calendarOpen
                                            ? _primaryBlue
                                            : const Color(0xFF475569),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              InlineCalendarDropdown(
                                expanded: _calendarOpen,
                                initialDate: _viewModel.startDate,
                                firstDate: DateTime(DateTime.now().year - 1),
                                lastDate: DateTime(DateTime.now().year + 5),
                                onDateSelected: (date) {
                                  _viewModel.setStartDate(date);
                                  setState(() => _calendarOpen = false);
                                },
                                onCancel: () =>
                                    setState(() => _calendarOpen = false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FieldCard(
                          label: 'TASK STATUS NAME',
                          child: _PillDropdown(
                            key: ValueKey(
                              'status_${_viewModel.selectedTaskType?.id}_${_viewModel.statuses.length}',
                            ),
                            value: _viewModel.selectedStatus,
                            options: _viewModel.statuses,
                            hint: _viewModel.selectedTaskType == null
                                ? 'Select Task Type first'
                                : (_viewModel.isLoadingStatuses
                                      ? 'Loading...'
                                      : 'Select Task Status'),
                            onChanged: _viewModel.selectStatus,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FieldCard(
                          label: 'ASSIGNED TO',
                          child: _PillDropdown(
                            key: ValueKey(
                              'user_${_viewModel.selectedTaskType?.id}_${_viewModel.users.length}',
                            ),
                            value: _viewModel.selectedUser,
                            options: _viewModel.users,
                            hint: _viewModel.selectedTaskType == null
                                ? 'Select Task Type first'
                                : (_viewModel.isLoadingUsers
                                      ? 'Loading...'
                                      : 'Select User'),
                            onChanged: _viewModel.selectUser,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FieldCard(
                          label: 'DESCRIPTION',
                          child: TextField(
                            controller: _descController,
                            onChanged: _viewModel.setDescription,
                            minLines: 4,
                            maxLines: 6,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter task description...',
                              hintStyle: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF94A3B8),
                              ),
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.all(14),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: _fieldBorder,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: _primaryBlue,
                                  width: 1.3,
                                ),
                              ),
                            ),
                          ),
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
                _FooterBar(
                  hPad: hPad,
                  isSubmitting: _viewModel.isSubmitting,
                  primaryBlue: _primaryBlue,
                  onCancel: () => Navigator.of(context).pop(),
                  onSubmit: _handleSubmit,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.hPad, required this.onClose});

  final double hPad;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 14, hPad - 6, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: Color(0xFFE9EDF5))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Create Task',
            style: TextStyle(
              fontSize: Responsive.sp(20, min: 18, max: 22),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          IconButton(
            onPressed: onClose,
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 22,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.label,
    required this.child,
    this.isRequired = false,
  });

  final String label;
  final Widget child;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _CreateTaskPageState._cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.45,
                color: Color(0xFF334155),
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: Color(0xFFDC2626)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _PillDropdown extends StatelessWidget {
  const _PillDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.hint,
    required this.onChanged,
  });

  final TaskDropdownOption? value;
  final List<TaskDropdownOption> options;
  final String hint;
  final ValueChanged<TaskDropdownOption?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selectedId = options.any((o) => o.id == value?.id) ? value?.id : null;

    return DropdownButtonFormField<int>(
      initialValue: selectedId,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: Color(0xFF475569),
      ),
      hint: Text(
        hint,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w400,
          color: Color(0xFF64748B),
        ),
      ),
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: _CreateTaskPageState._fieldBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _CreateTaskPageState._fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: _CreateTaskPageState._primaryBlue,
            width: 1.3,
          ),
        ),
      ),
      items: options
          .map(
            (opt) => DropdownMenuItem<int>(
              value: opt.id,
              child: Text(opt.label, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (id) {
        if (id == null) {
          onChanged(null);
          return;
        }
        final picked = options.where((o) => o.id == id).firstOrNull;
        onChanged(picked);
      },
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar({
    required this.hPad,
    required this.isSubmitting,
    required this.primaryBlue,
    required this.onCancel,
    required this.onSubmit,
  });

  final double hPad;
  final bool isSubmitting;
  final Color primaryBlue;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: Color(0xFFE9EDF5))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: isSubmitting ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: isSubmitting ? null : onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryBlue,
                  disabledBackgroundColor: primaryBlue.withValues(alpha: 0.65),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: isSubmitting
                    ? const CupertinoActivityIndicator(
                        color: Colors.white,
                        radius: 10,
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Create Task',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.add_rounded, size: 18),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
