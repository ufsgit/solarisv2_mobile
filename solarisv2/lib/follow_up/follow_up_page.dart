import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/inline_calendar_card.dart';
import 'follow_up_viewmodel.dart';

class _FollowUpMetrics {
  _FollowUpMetrics()
      : pagePaddingH = Responsive.w(0.04, min: 12, max: 22),
        pagePaddingV = Responsive.h(0.018, min: 12, max: 20),
        sectionGap = Responsive.h(0.018, min: 12, max: 20),
        cardPaddingH = Responsive.w(0.045, min: 14, max: 22),
        cardPaddingV = Responsive.h(0.018, min: 12, max: 18),
        cardRadius = Responsive.w(0.05, min: 16, max: 22),
        labelWidth = Responsive.w(0.22, min: 78, max: 104),
        iconSize = Responsive.w(0.05, min: 18, max: 22),
        titleFont = Responsive.sp(18, min: 16, max: 20),
        bodyFont = Responsive.sp(14, min: 13, max: 15.5),
        smallFont = Responsive.sp(12.5, min: 11.5, max: 14),
        tinyFont = Responsive.sp(11, min: 10, max: 12.5),
        backButtonSize = Responsive.w(0.095, min: 34, max: 42),
        rowPaddingV = Responsive.h(0.014, min: 10, max: 15);

  final double pagePaddingH;
  final double pagePaddingV;
  final double sectionGap;
  final double cardPaddingH;
  final double cardPaddingV;
  final double cardRadius;
  final double labelWidth;
  final double iconSize;
  final double titleFont;
  final double bodyFont;
  final double smallFont;
  final double tinyFont;
  final double backButtonSize;
  final double rowPaddingV;
}

class FollowUpPage extends StatefulWidget {
  const FollowUpPage({
    super.key,
    required this.leadName,
    this.phone = '+91 9700000001',
    this.initialStatus = 'Contacted',
  });

  final String leadName;
  final String phone;
  final String initialStatus;

  @override
  State<FollowUpPage> createState() => _FollowUpPageState();
}

class _FollowUpPageState extends State<FollowUpPage> {
  late final FollowUpViewModel _viewModel;
  final TextEditingController _remarksController = TextEditingController();
  String? _activeCalendarTarget;

  @override
  void initState() {
    super.initState();
    _viewModel = FollowUpViewModel(
      leadName: widget.leadName,
      phone: widget.phone,
      initialStatus: widget.initialStatus,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.surfaceMuted),
                ...options.map((option) {
                  final selected = option == current;
                  return ListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onSelected(option);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _toggleEntryCalendar() {
    setState(() {
      _activeCalendarTarget = _activeCalendarTarget == 'entry'
          ? null
          : 'entry';
    });
  }

  void _toggleNextCalendar() {
    setState(() {
      _activeCalendarTarget = _activeCalendarTarget == 'next' ? null : 'next';
    });
  }

  Future<void> _pickNextTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _viewModel.nextTime ?? TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    _viewModel.setNextTime(time);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'dd/mm/yyyy';
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    return '$dd/$mm/${dt.year}';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:-- --';
    final h = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final m = time.minute.toString().padLeft(2, '0');
    final p = time.hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:$m $p';
  }

  String _formatEntryDateTime(DateTime? dt) {
    if (dt == null) return 'dd/mm/yyyy  --:-- --';
    return '${_formatDate(dt)}  ${_formatTime(TimeOfDay.fromDateTime(dt))}';
  }

  Color _statusDotColor(String status) {
    return switch (status) {
      'New' => AppColors.primary,
      'Scheduled' => const Color(0xFF7C3AED),
      'Completed' => const Color(0xFF22C55E),
      'Pending' => const Color(0xFF9333EA),
      _ => const Color(0xFFF59E0B),
    };
  }

  void _save() {
    final model = _viewModel.buildFollowUp(remarks: _remarksController.text);
    Navigator.of(context).pop(model);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Follow-up saved for ${model.leadName}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = _FollowUpMetrics();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leadingWidth: m.backButtonSize + 24,
        leading: Center(
          child: Material(
            color: AppColors.surface,
            shape: CircleBorder(
              side: BorderSide(color: AppColors.border.withValues(alpha: 0.9)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: SizedBox(
                width: m.backButtonSize,
                height: m.backButtonSize,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.primaryDark,
                  size: m.iconSize + 4,
                ),
              ),
            ),
          ),
        ),
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add follow-up',
              style: TextStyle(
                fontSize: m.titleFont,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${widget.leadName} · ${widget.phone}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: m.smallFont,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          Material(
            color: AppColors.surface,
            shape: CircleBorder(
              side: BorderSide(color: AppColors.primaryBorder),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${widget.phone}')),
                );
              },
              child: SizedBox(
                width: m.backButtonSize,
                height: m.backButtonSize,
                child: Icon(
                  Icons.call_outlined,
                  color: AppColors.primaryDark,
                  size: m.iconSize - 1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: EdgeInsets.only(right: m.pagePaddingH),
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(0.055, min: 20, max: 28),
                  vertical: Responsive.h(0.012, min: 10, max: 13),
                ),
                minimumSize: Size(
                  Responsive.w(0.20, min: 74, max: 92),
                  Responsive.h(0.045, min: 38, max: 44),
                ),
              ),
              child: Text(
                'Save',
                style: TextStyle(
                  fontSize: m.bodyFont,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              m.pagePaddingH,
              m.pagePaddingV,
              m.pagePaddingH,
              m.pagePaddingV * 2,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    _FollowUpCard(
                      metrics: m,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: _toggleEntryCalendar,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: m.rowPaddingV,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: m.labelWidth,
                                    child: Text(
                                      'Entry',
                                      style: TextStyle(
                                        fontSize: m.bodyFont,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      _formatEntryDateTime(
                                        _viewModel.entryDateTime,
                                      ),
                                      style: TextStyle(
                                        fontSize: m.bodyFont,
                                        color: _viewModel.entryDateTime == null
                                            ? AppColors.textPrimary
                                            : AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: m.iconSize - 2,
                                    color: _activeCalendarTarget == 'entry'
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          AnimatedCrossFade(
                            firstChild: InlineCalendarCard(
                              key: const ValueKey('entry_calendar'),
                              initialDate:
                                  _viewModel.entryDateTime ?? DateTime.now(),
                              onCancel: () =>
                                  setState(() => _activeCalendarTarget = null),
                              onSetDate: (date) async {
                                setState(() => _activeCalendarTarget = null);
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.fromDateTime(
                                    _viewModel.entryDateTime ?? DateTime.now(),
                                  ),
                                );
                                final t = time ?? TimeOfDay.now();
                                _viewModel.setEntryDateTime(
                                  DateTime(
                                    date.year,
                                    date.month,
                                    date.day,
                                    t.hour,
                                    t.minute,
                                  ),
                                );
                              },
                            ),
                            secondChild: const SizedBox.shrink(),
                            crossFadeState: _activeCalendarTarget == 'entry'
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            duration: const Duration(milliseconds: 240),
                          ),
                          const _RowDivider(),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: m.rowPaddingV * 0.65,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: m.labelWidth,
                                  child: Text(
                                    'Follow-up',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Schedule next call',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: 0.80,
                                  alignment: Alignment.centerRight,
                                  child: Switch(
                                    value: _viewModel.followUpEnabled,
                                    onChanged: _viewModel.setFollowUpEnabled,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: AppColors.primary,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: AppColors.border,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _RowDivider(),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: m.rowPaddingV,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: m.labelWidth,
                                  child: Text(
                                    'Next',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: _viewModel.followUpEnabled
                                        ? _toggleNextCalendar
                                        : null,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _formatDate(_viewModel.nextDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: m.bodyFont,
                                              color: _viewModel.followUpEnabled
                                                  ? (_viewModel.nextDate == null
                                                        ? AppColors.textPrimary
                                                        : AppColors.primaryDark)
                                                  : AppColors.textMuted,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          size: m.iconSize - 2,
                                          color: _viewModel.followUpEnabled
                                              ? (_activeCalendarTarget == 'next'
                                                    ? AppColors.primary
                                                    : AppColors.textPrimary)
                                              : AppColors.textMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 22,
                                  width: 1,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  color: AppColors.border,
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: _viewModel.followUpEnabled
                                        ? _pickNextTime
                                        : null,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _formatTime(_viewModel.nextTime),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: m.bodyFont,
                                              color: _viewModel.followUpEnabled
                                                  ? (_viewModel.nextTime == null
                                                        ? AppColors.textPrimary
                                                        : AppColors.primaryDark)
                                                  : AppColors.textMuted,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.access_time_rounded,
                                          size: m.iconSize - 1,
                                          color: _viewModel.followUpEnabled
                                              ? AppColors.textPrimary
                                              : AppColors.textMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedCrossFade(
                            firstChild: InlineCalendarCard(
                              key: const ValueKey('next_calendar'),
                              initialDate:
                                  _viewModel.nextDate ?? DateTime.now(),
                              onCancel: () =>
                                  setState(() => _activeCalendarTarget = null),
                              onSetDate: (date) {
                                _viewModel.setNextDate(date);
                                setState(() => _activeCalendarTarget = null);
                              },
                            ),
                            secondChild: const SizedBox.shrink(),
                            crossFadeState: _activeCalendarTarget == 'next'
                                ? CrossFadeState.showFirst
                                : CrossFadeState.showSecond,
                            duration: const Duration(milliseconds: 240),
                          ),
                          const _RowDivider(),
                          Padding(
                            padding: EdgeInsets.only(
                              top: m.rowPaddingV * 0.65,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Send reminder',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: 0.80,
                                  alignment: Alignment.centerRight,
                                  child: Switch(
                                    value: _viewModel.sendReminder,
                                    onChanged: _viewModel.setSendReminder,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: AppColors.primary,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: AppColors.border,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: m.sectionGap),
                    _FollowUpCard(
                      metrics: m,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _pickOption(
                              title: 'Select Status',
                              options: FollowUpViewModel.statusOptions,
                              current: _viewModel.status,
                              onSelected: _viewModel.setStatus,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: m.rowPaddingV,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: m.labelWidth,
                                    child: Text(
                                      'Status',
                                      style: TextStyle(
                                        fontSize: m.bodyFont,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: _statusDotColor(_viewModel.status),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _viewModel.status,
                                      style: TextStyle(
                                        fontSize: m.bodyFont,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: m.iconSize,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const _RowDivider(),
                          _DropdownRow(
                            label: 'Transfer',
                            value: _viewModel.transferStatus,
                            placeholder: 'Select status',
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Transfer To',
                              options: FollowUpViewModel.transferOptions,
                              current: _viewModel.transferStatus,
                              onSelected: _viewModel.setTransferStatus,
                            ),
                          ),
                          const _RowDivider(),
                          _DropdownRow(
                            label: 'Assign to',
                            value: _viewModel.assignedTo,
                            placeholder: 'Select user',
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Assign To User',
                              options: FollowUpViewModel.userOptions,
                              current: _viewModel.assignedTo,
                              onSelected: _viewModel.setAssignedTo,
                            ),
                          ),
                          const _RowDivider(),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _pickOption(
                                      title: 'Select Branch',
                                      options: FollowUpViewModel.branchOptions,
                                      current: _viewModel.branch,
                                      onSelected: _viewModel.setBranch,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top: m.rowPaddingV,
                                        bottom: 4,
                                        right: 8,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'BRANCH',
                                            style: TextStyle(
                                              fontSize: m.tinyFont,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.6,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _viewModel.branch ?? 'Select',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: m.bodyFont,
                                              fontWeight:
                                                  _viewModel.branch == null
                                                      ? FontWeight.w400
                                                      : FontWeight.w600,
                                              color: _viewModel.branch == null
                                                  ? AppColors.textSecondary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  color: AppColors.surfaceMuted,
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _pickOption(
                                      title: 'Select Department',
                                      options:
                                          FollowUpViewModel.departmentOptions,
                                      current: _viewModel.department,
                                      onSelected: _viewModel.setDepartment,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        top: m.rowPaddingV,
                                        bottom: 4,
                                        left: 14,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'DEPARTMENT',
                                            style: TextStyle(
                                              fontSize: m.tinyFont,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.6,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _viewModel.department ?? 'Select',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: m.bodyFont,
                                              fontWeight:
                                                  _viewModel.department == null
                                                      ? FontWeight.w400
                                                      : FontWeight.w600,
                                              color:
                                                  _viewModel.department == null
                                                      ? AppColors.textSecondary
                                                      : AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: m.sectionGap),
                    _FollowUpCard(
                      metrics: m,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Remarks',
                            style: TextStyle(
                              fontSize: m.bodyFont,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _remarksController,
                            maxLines: 4,
                            minLines: 3,
                            style: TextStyle(
                              fontSize: m.bodyFont,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'What was discussed? Next steps?',
                              hintStyle: TextStyle(
                                fontSize: m.bodyFont,
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({required this.metrics, required this.child});

  final _FollowUpMetrics metrics;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.cardPaddingH,
        vertical: metrics.cardPaddingV,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(metrics.cardRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DropdownRow extends StatelessWidget {
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.metrics,
    required this.onTap,
  });

  final String label;
  final String? value;
  final String placeholder;
  final _FollowUpMetrics metrics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
        child: Row(
          children: [
            SizedBox(
              width: metrics.labelWidth,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: metrics.bodyFont,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value ?? placeholder,
                style: TextStyle(
                  fontSize: metrics.bodyFont,
                  color: value == null
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: metrics.iconSize,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.surfaceMuted);
  }
}
