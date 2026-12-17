import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/pulsing_loader.dart';
import 'new_booking_model.dart';
import 'new_booking_viewmodel.dart';

class _NewBookingMetrics {
  _NewBookingMetrics()
    : pagePaddingH = Responsive.w(0.042, min: 14, max: 22),
      pagePaddingV = Responsive.h(0.018, min: 12, max: 20),
      sectionGap = Responsive.h(0.018, min: 12, max: 20),
      cardPaddingH = Responsive.w(0.044, min: 14, max: 20),
      cardPaddingV = Responsive.h(0.016, min: 12, max: 18),
      cardRadius = Responsive.w(0.052, min: 18, max: 22),
      labelWidth = Responsive.w(0.24, min: 82, max: 110),
      iconBoxSize = Responsive.w(0.088, min: 32, max: 38),
      iconSize = Responsive.w(0.048, min: 17, max: 21),
      titleFont = Responsive.sp(18.5, min: 17, max: 21),
      sectionFont = Responsive.sp(15.5, min: 14.5, max: 17.5),
      bodyFont = Responsive.sp(14.5, min: 13.5, max: 16),
      smallFont = Responsive.sp(13, min: 12, max: 14.5),
      backButtonSize = Responsive.w(0.095, min: 34, max: 40),
      rowPaddingV = Responsive.h(0.013, min: 9, max: 14);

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

  Future<void> _showPickerSheet({
    required String title,
    required WidgetBuilder bodyBuilder,
  }) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              color: AppColors.surface.withValues(alpha: 0.94),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 16),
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
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Divider(height: 1, color: AppColors.surfaceMuted),
                      bodyBuilder(sheetContext),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickMultiEnquiry() async {
    final tempSelected = List<String>.from(_viewModel.enquiryFor);
    await _showPickerSheet(
      title: 'Select Enquiry For',
      bodyBuilder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...NewBookingViewModel.enquiryOptions.map((option) {
                  final isChecked = tempSelected.contains(option);
                  return CheckboxListTile(
                    value: isChecked,
                    activeColor: AppColors.primary,
                    checkboxShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight:
                            isChecked ? FontWeight.w700 : FontWeight.w500,
                        color: isChecked
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    onChanged: (checked) {
                      HapticFeedback.selectionClick();
                      setSheetState(() {
                        if (checked == true) {
                          if (!tempSelected.contains(option)) {
                            tempSelected.add(option);
                          }
                        } else {
                          tempSelected.remove(option);
                        }
                      });
                    },
                  );
                }),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: FilledButton(
                    onPressed: () {
                      _viewModel.setEnquiryForList(tempSelected);
                      Navigator.pop(sheetContext);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _pickOption({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String> onSelected,
  }) async {
    await _showPickerSheet(
      title: title,
      bodyBuilder: (sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final selected = option == current;
            return ListTile(
              title: Text(
                option,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      selected ? AppColors.primaryDark : AppColors.textPrimary,
                ),
              ),
              trailing: selected
                  ? const Icon(
                      CupertinoIcons.checkmark_alt,
                      color: AppColors.primary,
                    )
                  : null,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(option);
                Navigator.pop(sheetContext);
              },
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _pickFollowUpDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _viewModel.followUpDateTime ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved lead for ${saved.name}')));
  }

  @override
  Widget build(BuildContext context) {
    final m = _NewBookingMetrics();

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 4),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AppBar(
              backgroundColor: AppColors.surface.withValues(alpha: 0.82),
              elevation: 0,
              centerTitle: true,
              leadingWidth: m.backButtonSize + 24,
              leading: Center(
                child: Material(
                  color: AppColors.surfaceMuted,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: m.backButtonSize,
                      height: m.backButtonSize,
                      child: Icon(
                        CupertinoIcons.back,
                        color: AppColors.primary,
                        size: m.iconSize + 1,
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
                  letterSpacing: -0.4,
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
                          disabledBackgroundColor: AppColors.primary.withValues(
                            alpha: 0.65,
                          ),
                          shape: const StadiumBorder(),
                          padding: EdgeInsets.symmetric(
                            horizontal: m.cardPaddingH,
                            vertical: 10,
                          ),
                          minimumSize: Size.zero,
                          elevation: 0,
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
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final topInset = MediaQuery.paddingOf(context).top + m.pagePaddingV;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              m.pagePaddingH,
              topInset,
              m.pagePaddingH,
              m.pagePaddingV * 2.5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    _buildContactSection(m),
                    SizedBox(height: m.sectionGap),
                    _buildStatusSection(m),
                    SizedBox(height: m.sectionGap),
                    _buildOrganisationSection(m),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContactSection(_NewBookingMetrics m) {
    return _SectionCard(
      title: 'Contact',
      icon: CupertinoIcons.person_crop_circle_fill,
      accentColor: AppColors.primary,
      expanded: _viewModel.contactExpanded,
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleContactExpanded();
      },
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
    );
  }

  Widget _buildStatusSection(_NewBookingMetrics m) {
    return _SectionCard(
      title: 'Status & follow-up',
      icon: CupertinoIcons.sparkles,
      accentColor: const Color(0xFFF59E0B),
      expanded: _viewModel.statusExpanded,
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleStatusExpanded();
      },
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
              padding: EdgeInsets.symmetric(vertical: m.rowPaddingV),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _viewModel.status,
                          style: TextStyle(
                            fontSize: m.smallFont,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    CupertinoIcons.chevron_down,
                    color: AppColors.textMuted,
                    size: m.iconSize - 2,
                  ),
                ],
              ),
            ),
          ),
          const _RowDivider(),
          Padding(
            padding: EdgeInsets.symmetric(vertical: m.rowPaddingV - 1),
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
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      _viewModel.setPriority(value);
                    },
                    fontSize: m.smallFont,
                  ),
                ),
              ],
            ),
          ),
          const _RowDivider(),
          Padding(
            padding: EdgeInsets.only(top: m.rowPaddingV - 2, bottom: 2),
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
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _formatFollowUp(_viewModel.followUpDateTime),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: m.smallFont,
                                color: !_viewModel.followUpEnabled
                                    ? AppColors.textMuted
                                    : _viewModel.followUpDateTime == null
                                    ? AppColors.textSecondary
                                    : AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            CupertinoIcons.calendar,
                            size: m.iconSize - 1,
                            color: _viewModel.followUpEnabled
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CupertinoSwitch(
                  value: _viewModel.followUpEnabled,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    _viewModel.setFollowUpEnabled(value);
                  },
                  activeTrackColor: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrganisationSection(_NewBookingMetrics m) {
    return _SectionCard(
      title: 'Organisation & assignment',
      icon: CupertinoIcons.building_2_fill,
      accentColor: const Color(0xFF7C3AED),
      expanded: _viewModel.orgExpanded,
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleOrgExpanded();
      },
      metrics: m,
      child: Column(
        children: [
          _OrgSelectRow(
            icon: CupertinoIcons.building_2_fill,
            iconColor: AppColors.primary,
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
            icon: CupertinoIcons.location_solid,
            iconColor: const Color(0xFF10B981),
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
            icon: CupertinoIcons.square_stack_3d_up_fill,
            iconColor: const Color(0xFF7C3AED),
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
            icon: CupertinoIcons.tag_fill,
            iconColor: const Color(0xFFF59E0B),
            label: 'Enquiry for',
            value: _viewModel.enquiryForSummary,
            metrics: m,
            onTap: _pickMultiEnquiry,
          ),
          const _RowDivider(),
          _OrgSelectRow(
            icon: CupertinoIcons.person_fill,
            iconColor: const Color(0xFF0EA5E9),
            label: 'Assigned to',
            value: _viewModel.assignedTo,
            placeholder: 'Select user',
            metrics: m,
            onTap: () => _pickOption(
              title: 'Assign to User',
              options: NewBookingViewModel.userOptions,
              current: _viewModel.assignedTo,
              onSelected: _viewModel.setAssignedTo,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.expanded,
    required this.onToggle,
    required this.metrics,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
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
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: accentColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: metrics.sectionFont,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.0 : 0.5,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      CupertinoIcons.chevron_up,
                      color: AppColors.textMuted,
                      size: metrics.iconSize - 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: child,
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeOutCubic,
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

  Color _priorityColor(LeadPriority priority) {
    return switch (priority) {
      LeadPriority.low => const Color(0xFF10B981),
      LeadPriority.medium => const Color(0xFFF59E0B),
      LeadPriority.high => const Color(0xFFEF4444),
    };
  }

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
                    final activeColor = _priorityColor(priority);

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onChanged(priority),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isSelected) ...[
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: activeColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                              ],
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                style: TextStyle(
                                  fontSize: widget.fontSize,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? activeColor
                                      : AppColors.textSecondary,
                                ),
                                child: Text(label),
                              ),
                            ],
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
    required this.iconColor,
    required this.label,
    required this.value,
    required this.metrics,
    required this.onTap,
    this.placeholder = 'Select',
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final _NewBookingMetrics metrics;
  final VoidCallback onTap;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
        child: Row(
          children: [
            Container(
              width: metrics.iconBoxSize,
              height: metrics.iconBoxSize,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: metrics.iconSize, color: iconColor),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: metrics.bodyFont,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value ?? placeholder,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: metrics.bodyFont,
                  color: value == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                  fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              CupertinoIcons.chevron_forward,
              size: metrics.iconSize - 2,
              color: AppColors.textMuted,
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
