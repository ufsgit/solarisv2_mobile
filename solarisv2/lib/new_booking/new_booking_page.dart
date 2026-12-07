import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
import 'new_booking_model.dart';
import 'new_booking_viewmodel.dart';

class _NewBookingMetrics {
  _NewBookingMetrics()
    : pagePaddingH = Responsive.w(0.04, min: 12, max: 22),
      pagePaddingV = Responsive.h(0.018, min: 12, max: 20),
      sectionGap = Responsive.h(0.018, min: 12, max: 20),
      cardPaddingH = Responsive.w(0.045, min: 14, max: 22),
      cardPaddingV = Responsive.h(0.018, min: 12, max: 18),
      cardRadius = Responsive.w(0.05, min: 16, max: 22),
      labelWidth = Responsive.w(0.24, min: 80, max: 112),
      iconBoxSize = Responsive.w(0.092, min: 32, max: 42),
      iconSize = Responsive.w(0.05, min: 18, max: 22),
      titleFont = Responsive.sp(19, min: 17, max: 21),
      sectionFont = Responsive.sp(16, min: 14.5, max: 18),
      bodyFont = Responsive.sp(14, min: 13, max: 15.5),
      smallFont = Responsive.sp(13, min: 12, max: 14.5),
      backButtonSize = Responsive.w(0.095, min: 34, max: 42),
      rowPaddingV = Responsive.h(0.013, min: 8, max: 14);

  final double pagePaddingH;
  final double pagePaddingV;
  final double sectionGap;
  final double cardPaddingH;
  final double cardPaddingV;
  final double cardRadius;
  final double labelWidth;
  final double iconBoxSize;
  final double iconSize;
  final double titleFont;
  final double sectionFont;
  final double bodyFont;
  final double smallFont;
  final double backButtonSize;
  final double rowPaddingV;
}

class NewBookingPage extends StatefulWidget {
  const NewBookingPage({super.key});

  @override
  State<NewBookingPage> createState() => _NewBookingPageState();
}

class _NewBookingPageState extends State<NewBookingPage> {
  final NewBookingViewModel _viewModel = NewBookingViewModel();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void dispose() {
    _viewModel.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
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
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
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

  Future<void> _pickFollowUpDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _viewModel.followUpDateTime ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_viewModel.followUpDateTime ?? now),
    );
    if (!mounted) return;

    final time = pickedTime ?? TimeOfDay.fromDateTime(now);
    _viewModel.setFollowUpDateTime(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        time.hour,
        time.minute,
      ),
    );
  }

  String _formatFollowUp(DateTime? dt) {
    if (dt == null) return 'dd/mm/yyyy  --:-- --';
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final yyyy = dt.year.toString();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$dd/$mm/$yyyy  ${hour12.toString().padLeft(2, '0')}:$min $period';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await _viewModel.saveLead(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      address: _addressController.text,
    );
    if (!mounted) return;

    if (saved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage ?? 'Failed to add lead'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    Navigator.of(context).pop(saved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved lead for ${saved.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = _NewBookingMetrics();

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
        title: Text(
          'New lead',
          style: TextStyle(
            fontSize: m.titleFont,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: m.pagePaddingH),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                return FilledButton(
                  onPressed: _viewModel.isSaving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor:
                        AppColors.primary.withValues(alpha: 0.7),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.symmetric(
                      horizontal: m.cardPaddingH,
                      vertical: 15,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: _viewModel.isSaving
                      ? const PulsingLoader(dotSize: 6, spacing: 4)
                      : Text(
                          'Save',
                          style: TextStyle(
                            fontSize: m.bodyFont,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                );
              },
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
                    _SectionCard(
                      title: 'Contact',
                      expanded: _viewModel.contactExpanded,
                      onToggle: _viewModel.toggleContactExpanded,
                      metrics: m,
                      child: Column(
                        children: [
                          _InlineTextRow(
                            label: 'Name',
                            hint: 'Full name',
                            controller: _nameController,
                            metrics: m,
                            textCapitalization: TextCapitalization.words,
                          ),
                          const _RowDivider(),
                          _InlineTextRow(
                            label: 'Phone',
                            hint: 'Mobile number',
                            controller: _phoneController,
                            metrics: m,
                            keyboardType: TextInputType.phone,
                          ),
                          const _RowDivider(),
                          _InlineTextRow(
                            label: 'Email',
                            hint: 'name@example.com',
                            controller: _emailController,
                            metrics: m,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const _RowDivider(),
                          _InlineTextRow(
                            label: 'Address',
                            hint: 'Street, city',
                            controller: _addressController,
                            metrics: m,
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: m.sectionGap),
                    _SectionCard(
                      title: 'Status & follow-up',
                      expanded: _viewModel.statusExpanded,
                      onToggle: _viewModel.toggleStatusExpanded,
                      metrics: m,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _pickOption(
                              title: 'Select Status',
                              options: NewBookingViewModel.statusOptions,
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
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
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
                                    color: AppColors.textSecondary,
                                    size: m.iconSize,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const _RowDivider(),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: m.rowPaddingV - 2,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: m.labelWidth,
                                  child: Text(
                                    'Priority',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _PrioritySegmentedControl(
                                    selected: _viewModel.priority,
                                    onChanged: _viewModel.setPriority,
                                    fontSize: m.smallFont,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _RowDivider(),
                          Padding(
                            padding: EdgeInsets.only(
                              top: m.rowPaddingV - 2,
                              bottom: 2,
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
                                  child: InkWell(
                                    onTap: _viewModel.followUpEnabled
                                        ? _pickFollowUpDateTime
                                        : null,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _formatFollowUp(
                                                _viewModel.followUpDateTime,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: m.smallFont,
                                                color:
                                                    _viewModel
                                                            .followUpDateTime ==
                                                        null
                                                    ? AppColors.textPrimary
                                                    : AppColors.primaryDark,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            size: m.iconSize - 2,
                                            color: _viewModel.followUpEnabled
                                                ? AppColors.textPrimary
                                                : AppColors.textMuted,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Switch(
                                  value: _viewModel.followUpEnabled,
                                  onChanged: _viewModel.setFollowUpEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: AppColors.primary,
                                  inactiveThumbColor: Colors.white,
                                  inactiveTrackColor: AppColors.border,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: m.sectionGap),
                    _SectionCard(
                      title: 'Organisation & assignment',
                      expanded: _viewModel.orgExpanded,
                      onToggle: _viewModel.toggleOrgExpanded,
                      metrics: m,
                      child: Column(
                        children: [
                          _OrgSelectRow(
                            icon: Icons.business_rounded,
                            label: 'Company',
                            value: _viewModel.company,
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Select Company',
                              options: NewBookingViewModel.companyOptions,
                              current: _viewModel.company,
                              onSelected: _viewModel.setCompany,
                            ),
                          ),
                          const _RowDivider(),
                          _OrgSelectRow(
                            icon: Icons.location_on_outlined,
                            label: 'Branch',
                            value: _viewModel.branch,
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Select Branch',
                              options: NewBookingViewModel.branchOptions,
                              current: _viewModel.branch,
                              onSelected: _viewModel.setBranch,
                            ),
                          ),
                          const _RowDivider(),
                          _OrgSelectRow(
                            icon: Icons.layers_outlined,
                            label: 'Department',
                            value: _viewModel.department,
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Select Department',
                              options: NewBookingViewModel.departmentOptions,
                              current: _viewModel.department,
                              onSelected: _viewModel.setDepartment,
                            ),
                          ),
                          const _RowDivider(),
                          _OrgSelectRow(
                            icon: Icons.sell_outlined,
                            label: 'Enquiry for',
                            value: _viewModel.enquiryFor,
                            metrics: m,
                            onTap: () => _pickOption(
                              title: 'Select Enquiry',
                              options: NewBookingViewModel.enquiryOptions,
                              current: _viewModel.enquiryFor,
                              onSelected: _viewModel.setEnquiryFor,
                            ),
                          ),
                          const _RowDivider(),
                          InkWell(
                            onTap: () => _pickOption(
                              title: 'Assign to User',
                              options: NewBookingViewModel.userOptions,
                              current: _viewModel.assignedTo,
                              onSelected: _viewModel.setAssignedTo,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: m.rowPaddingV,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: m.iconBoxSize,
                                    height: m.iconBoxSize,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: m.iconSize,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      'Assigned to',
                                      style: TextStyle(
                                        fontSize: m.bodyFont,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _viewModel.assignedTo ?? 'Select user',
                                    style: TextStyle(
                                      fontSize: m.bodyFont,
                                      color: _viewModel.assignedTo == null
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary,
                                      fontWeight: _viewModel.assignedTo == null
                                          ? FontWeight.w400
                                          : FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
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
                          Padding(
                            padding: EdgeInsets.only(
                              top: m.rowPaddingV,
                              bottom: 2,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: m.iconBoxSize,
                                  height: m.iconBoxSize,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.group_outlined,
                                    size: m.iconSize,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'select staff',
                                        style: TextStyle(
                                          fontSize: m.bodyFont,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _viewModel.viewers.isEmpty
                                            ? 'No viewers added'
                                            : _viewModel.viewers.join(', '),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: m.smallFont,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  onPressed: () => _pickOption(
                                    title: 'Add Viewer',
                                    options: NewBookingViewModel.userOptions,
                                    current: null,
                                    onSelected: _viewModel.addViewer,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primaryDark,
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                    shape: const StadiumBorder(),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: m.cardPaddingH * 0.75,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                  ),
                                  icon: Icon(Icons.add, size: m.iconSize - 3),
                                  label: Text(
                                    'Add',
                                    style: TextStyle(
                                      fontSize: m.smallFont,
                                      fontWeight: FontWeight.w600,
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
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.metrics,
    required this.child,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final _NewBookingMetrics metrics;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        metrics.cardPaddingH,
        metrics.cardPaddingV,
        metrics.cardPaddingH,
        metrics.cardPaddingV * 0.85,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: metrics.sectionFont,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.0 : 0.5,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: AppColors.textSecondary,
                      size: metrics.iconSize + 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: child,
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

class _InlineTextRow extends StatelessWidget {
  const _InlineTextRow({
    required this.label,
    required this.hint,
    required this.controller,
    required this.metrics,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final _NewBookingMetrics metrics;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV * 0.35),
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
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textCapitalization: textCapitalization,
              textInputAction: textInputAction,
              style: TextStyle(
                fontSize: metrics.bodyFont,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: metrics.bodyFont,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: metrics.rowPaddingV * 0.85,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrioritySegmentedControl extends StatefulWidget {
  const _PrioritySegmentedControl({
    required this.selected,
    required this.onChanged,
    required this.fontSize,
  });

  final LeadPriority selected;
  final ValueChanged<LeadPriority> onChanged;
  final double fontSize;

  @override
  State<_PrioritySegmentedControl> createState() =>
      _PrioritySegmentedControlState();
}

class _PrioritySegmentedControlState extends State<_PrioritySegmentedControl> {
  double? _dragLeft;

  void _finishDrag(double segmentWidth) {
    final dragLeft = _dragLeft;
    if (dragLeft == null) return;
    final nearestIndex = (dragLeft / segmentWidth).round().clamp(
      0,
      LeadPriority.values.length - 1,
    );
    setState(() => _dragLeft = null);
    widget.onChanged(LeadPriority.values[nearestIndex]);
  }

  @override
  Widget build(BuildContext context) {
    const priorities = LeadPriority.values;
    final selectedIndex = priorities.indexOf(widget.selected);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / priorities.length;
          final maxLeft = constraints.maxWidth - segmentWidth;
          final isDragging = _dragLeft != null;
          final currentLeft = _dragLeft ?? (selectedIndex * segmentWidth);
          final highlightedIndex = isDragging
              ? (currentLeft / segmentWidth).round().clamp(
                  0,
                  priorities.length - 1,
                )
              : selectedIndex;

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (details) {
              setState(() {
                _dragLeft = (details.localPosition.dx - segmentWidth / 2).clamp(
                  0.0,
                  maxLeft,
                );
              });
            },
            onHorizontalDragUpdate: (details) {
              setState(() {
                final base = _dragLeft ?? (selectedIndex * segmentWidth);
                _dragLeft = (base + details.delta.dx).clamp(0.0, maxLeft);
              });
            },
            onHorizontalDragEnd: (_) => _finishDrag(segmentWidth),
            onHorizontalDragCancel: () => _finishDrag(segmentWidth),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: isDragging
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  left: currentLeft,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: List.generate(priorities.length, (index) {
                    final priority = priorities[index];
                    final isSelected = index == highlightedIndex;
                    final label = switch (priority) {
                      LeadPriority.low => 'Low',
                      LeadPriority.medium => 'Medium',
                      LeadPriority.high => 'High',
                    };

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onChanged(priority),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 180),
                              style: TextStyle(
                                fontSize: widget.fontSize,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                              ),
                              child: Text(label),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrgSelectRow extends StatelessWidget {
  const _OrgSelectRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.metrics,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final _NewBookingMetrics metrics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
        child: Row(
          children: [
            Container(
              width: metrics.iconBoxSize,
              height: metrics.iconBoxSize,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: metrics.iconSize,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: metrics.bodyFont,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              value ?? 'Select',
              style: TextStyle(
                fontSize: metrics.bodyFont,
                color: value == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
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
