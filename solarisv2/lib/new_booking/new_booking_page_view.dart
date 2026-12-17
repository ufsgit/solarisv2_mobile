import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/tactile_scale.dart';
import 'new_booking_model.dart';
import 'new_booking_viewmodel.dart';
import 'widgets/scrolling_enquiry_text.dart';

class _NewBookingMetrics {
  _NewBookingMetrics()
    : pagePaddingH = Responsive.w(0.042, min: 14, max: 22),
      pagePaddingV = Responsive.h(0.018, min: 12, max: 20),
      sectionGap = Responsive.h(0.018, min: 12, max: 20),
      cardPaddingH = Responsive.w(0.044, min: 14, max: 20),
      cardPaddingV = Responsive.h(0.016, min: 12, max: 18),
      cardRadius = Responsive.w(0.052, min: 18, max: 22),
      labelWidth = Responsive.w(0.26, min: 86, max: 118),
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
  final TextEditingController _remarkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _showPickerSheet({
    required String title,
    required WidgetBuilder bodyBuilder,
  }) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: Responsive.h(0.72, min: 320, max: 560),
                ),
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
                        Flexible(child: bodyBuilder(sheetContext)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDropdownOption({
    required String title,
    required String type,
    String? parentId,
    String? currentName,
    required ValueChanged<DropdownOption> onSelected,
  }) async {
    await _showPickerSheet(
      title: title,
      bodyBuilder: (sheetContext) => _RemoteDropdownBody(
        fetch: (search) => _viewModel.fetchDropdownOptions(
          type: type,
          parentId: parentId,
          search: search,
        ),
        isSelected: (option) => option.name == currentName,
        onTapOption: (option) {
          HapticFeedback.selectionClick();
          onSelected(option);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  Future<void> _pickMultiEnquiry() async {
    final tempSelected = List<DropdownOption>.from(
      _viewModel.enquiryForOptions,
    );
    await _showPickerSheet(
      title: 'Select Enquiry For',
      bodyBuilder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: _RemoteDropdownBody(
                    fetch: (search) => _viewModel.fetchDropdownOptions(
                      type: 'enquiry_for',
                      search: search,
                    ),
                    isSelected: (option) => tempSelected.any(
                      (e) => e.id == option.id || e.name == option.name,
                    ),
                    multiSelect: true,
                    onTapOption: (option) {
                      HapticFeedback.selectionClick();
                      setSheetState(() {
                        final idx = tempSelected.indexWhere(
                          (e) => e.id == option.id || e.name == option.name,
                        );
                        if (idx >= 0) {
                          tempSelected.removeAt(idx);
                        } else {
                          tempSelected.add(option);
                        }
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _viewModel.setEnquiryForList(tempSelected);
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

  Future<void> _pickStaticOption({
    required String title,
    required List<String> options,
    required String? current,
    required ValueChanged<String> onSelected,
  }) async {
    await _showPickerSheet(
      title: title,
      bodyBuilder: (sheetContext) {
        return ListView(
          shrinkWrap: true,
          children: options.map((option) {
            final selected = option == current;
            return ListTile(
              title: Text(
                option,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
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

  Future<void> _pickStaticMultiOption({
    required String title,
    required List<String> options,
    required String? currentCsv,
    required ValueChanged<String> onSaved,
  }) async {
    final selected = (currentCsv ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    await _showPickerSheet(
      title: title,
      bodyBuilder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: options.map((option) {
                      final checked = selected.contains(option);
                      return CheckboxListTile(
                        value: checked,
                        activeColor: AppColors.primary,
                        checkboxShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        title: Text(
                          option,
                          style: TextStyle(
                            fontWeight: checked
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: checked
                                ? AppColors.primaryDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        onChanged: (_) {
                          HapticFeedback.selectionClick();
                          setSheetState(() {
                            if (checked) {
                              selected.remove(option);
                            } else {
                              selected.add(option);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      onSaved(selected.join(', '));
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

  Future<DateTime?> _showThemedDatePicker({DateTime? initial}) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 5),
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
  }

  Future<void> _pickFollowUpDate() async {
    final pickedDate = await _showThemedDatePicker(
      initial: _viewModel.followUpDateTime,
    );
    if (pickedDate == null || !mounted) return;
    _viewModel.setFollowUpDateTime(pickedDate);
  }

  String _formatDateYmd(DateTime? dt) {
    if (dt == null) return 'YYYY-MM-DD';
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await _viewModel.saveLead(
      name: _nameController.text,
      phone: _phoneController.text,
      email: _emailController.text,
      address: _addressController.text,
      remark: _remarkController.text,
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
              leadingWidth: m.backButtonSize + m.pagePaddingH + 8,
              leading: Padding(
                padding: EdgeInsets.only(left: m.pagePaddingH),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TactileScale(
                    onTap: () => Navigator.of(context).pop(),
                    enableHaptic: true,
                    pressedScale: 0.92,
                    child: Container(
                      width: m.backButtonSize,
                      height: m.backButtonSize,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                      ),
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
                  child: Center(
                    child: ListenableBuilder(
                      listenable: _viewModel,
                      builder: (context, _) {
                        return FilledButton(
                          onPressed: _viewModel.isSaving ? null : _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.primary
                                .withValues(alpha: 0.65),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 0,
                          ),
                          child: _viewModel.isSaving
                              ? const CupertinoActivityIndicator(
                                  color: Colors.white,
                                  radius: 9,
                                )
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
          final bottomInset = Responsive.safeBottom + m.pagePaddingV * 2;

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              m.pagePaddingH,
              topInset,
              m.pagePaddingH,
              bottomInset,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    _buildEnquirySection(m),
                    SizedBox(height: m.sectionGap),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: 0.98,
                            end: 1.0,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child:
                          (_viewModel.isLoadingDefaults ||
                              _viewModel.isLoadingCustomFields)
                          ? Column(
                              key: const ValueKey('loading'),
                              children: [
                                _buildLoadingCustomFieldsCard(m),
                                _FormSectionSkeleton(metrics: m),
                              ],
                            )
                          : _viewModel.customSections.isNotEmpty
                          ? Column(
                              key: ValueKey(
                                'sections_${_viewModel.customSections.length}',
                              ),
                              children: [
                                ..._viewModel.customSections.map(
                                  (section) => Padding(
                                    padding: EdgeInsets.only(
                                      bottom: m.sectionGap,
                                    ),
                                    child: _buildDynamicSection(section, m),
                                  ),
                                ),
                                _buildStatusAndAssignmentSection(m),
                              ],
                            )
                          : Column(
                              key: const ValueKey('fallback'),
                              children: [
                                _buildFallbackContactSection(m),
                                SizedBox(height: m.sectionGap),
                                _buildStatusAndAssignmentSection(m),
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

  Widget _buildEnquirySection(_NewBookingMetrics m) {
    final selectedNames = _viewModel.enquiryForOptions
        .map((e) => e.name)
        .toList();
    final placeholder = _viewModel.isLoadingDefaults
        ? 'Loading...'
        : 'Select enquiry';
    const pillAccent = Color(0xFF6366F1);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: m.cardPaddingH,
        vertical: m.cardPaddingV * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(m.cardRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              CupertinoIcons.tag,
              size: 17,
              color: Color(0xFFB45309),
            ),
          ),
          const SizedBox(width: 12),
          _FieldLabel(
            label: 'Enquiry\nfor',
            isRequired: true,
            fontSize: m.smallFont,
            fontWeight: FontWeight.w700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: TactileScale(
                onTap: _pickMultiEnquiry,
                enableHaptic: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: pillAccent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: pillAccent.withValues(alpha: 0.38),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: ScrollingEnquiryText(
                          items: selectedNames,
                          placeholder: placeholder,
                          style: TextStyle(
                            fontSize: m.smallFont,
                            fontWeight: FontWeight.w600,
                            color: selectedNames.isEmpty
                                ? AppColors.textSecondary
                                : const Color(0xFF3730A3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        CupertinoIcons.chevron_down,
                        size: 14,
                        color: Color(0xFF4F46E5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCustomFieldsCard(_NewBookingMetrics m) {
    return Padding(
      padding: EdgeInsets.only(bottom: m.sectionGap),
      child: _FormSectionSkeleton(metrics: m),
    );
  }

  Widget _buildFallbackContactSection(_NewBookingMetrics m) {
    return _SectionCard(
      title: 'Basic details',
      icon: CupertinoIcons.person,
      accentColor: const Color(0xFF6366F1),
      expanded: _viewModel.contactExpanded,
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleContactExpanded();
      },
      metrics: m,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StackedTextField(
            label: 'Lead name',
            isRequired: true,
            hint: 'Full name',
            controller: _nameController,
            metrics: m,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 14),
          _PhoneWithCodeField(
            label: 'Phone number',
            countryCode: _viewModel.countryCode,
            controller: _phoneController,
            metrics: m,
            onTapCountryCode: () => _pickDropdownOption(
              title: 'Select Country Code',
              type: 'country_code',
              currentName: _viewModel.countryCode,
              onSelected: (opt) => _viewModel.setCountryCode(opt.name),
            ),
          ),
          const SizedBox(height: 14),
          _StackedTextField(
            label: 'Email address',
            hint: 'name@example.com',
            controller: _emailController,
            metrics: m,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _StackedTextField(
            label: 'Address',
            hint: 'Street, city',
            controller: _addressController,
            metrics: m,
            maxLines: 3,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicSection(
    CustomFieldSection section,
    _NewBookingMetrics m,
  ) {
    final fields = section.fields;

    // Compact standalone Priority card when section only holds priority_name.
    if (fields.length == 1 && fields.first.fieldName == 'priority_name') {
      return _buildPriorityCard(fields.first, m);
    }

    final key = section.sectionId.isNotEmpty
        ? section.sectionId
        : section.sectionName;
    final hasPhone = fields.any((f) => f.fieldName == 'phone');
    final isAddressSection =
        section.sectionName.toLowerCase().contains('address') ||
        (fields.length == 1 && fields.first.fieldName == 'address');

    final visibleFields = fields
        .where((f) => !(hasPhone && f.fieldName == 'country_code'))
        .toList();

    return _SectionCard(
      title: section.sectionName,
      icon: isAddressSection ? CupertinoIcons.location : CupertinoIcons.person,
      accentColor: isAddressSection
          ? const Color(0xFF10B981)
          : const Color(0xFF6366F1),
      expanded: _viewModel.isSectionExpanded(key),
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleSectionExpanded(key);
      },
      metrics: m,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < visibleFields.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _buildDynamicFieldRow(
              visibleFields[i],
              m,
              hideLabel: isAddressSection && visibleFields.length == 1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriorityCard(CustomFieldDefinition field, _NewBookingMetrics m) {
    final priorityName =
        _viewModel.priorityOption?.name ?? _viewModel.priority.apiName;
    final color = switch (priorityName.toLowerCase()) {
      'high' => const Color(0xFFEF4444),
      'low' => const Color(0xFF10B981),
      _ => const Color(0xFFF59E0B),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: m.cardPaddingH,
        vertical: m.cardPaddingV * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(m.cardRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(CupertinoIcons.flag, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FieldLabel(
              label: field.fieldLabel,
              isRequired: field.isRequired,
              fontSize: m.sectionFont,
              fontWeight: FontWeight.w700,
            ),
          ),
          TactileScale(
            onTap: () => _pickDropdownOption(
              title: 'Select Priority',
              type: 'priority',
              currentName: priorityName,
              onSelected: _viewModel.setPriorityOption,
            ),
            enableHaptic: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.45)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    priorityName,
                    style: TextStyle(
                      fontSize: m.smallFont,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    CupertinoIcons.chevron_down,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicFieldRow(
    CustomFieldDefinition field,
    _NewBookingMetrics m, {
    bool hideLabel = false,
  }) {
    switch (field.fieldName) {
      case 'lead_name':
        return _StackedTextField(
          label: field.fieldLabel,
          isRequired: true,
          hint: 'Full name',
          controller: _nameController,
          metrics: m,
          textCapitalization: TextCapitalization.words,
        );
      case 'phone':
        return _PhoneWithCodeField(
          label: field.fieldLabel,
          countryCode: _viewModel.countryCode,
          controller: _phoneController,
          metrics: m,
          onTapCountryCode: () => _pickDropdownOption(
            title: 'Select Country Code',
            type: 'country_code',
            currentName: _viewModel.countryCode,
            onSelected: (opt) => _viewModel.setCountryCode(opt.name),
          ),
        );
      case 'email':
        return _StackedTextField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          hint: 'name@example.com',
          controller: _emailController,
          metrics: m,
          keyboardType: TextInputType.emailAddress,
        );
      case 'address':
        return _StackedTextField(
          label: hideLabel ? null : field.fieldLabel,
          isRequired: field.isRequired,
          hint: 'Street, city',
          controller: _addressController,
          metrics: m,
          maxLines: 3,
          fillColor: hideLabel
              ? const Color(0xFF10B981).withValues(alpha: 0.06)
              : AppColors.surfaceMuted,
          textInputAction: TextInputAction.newline,
        );
      case 'country_code':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: _viewModel.countryCode,
          placeholder: '+91',
          metrics: m,
          onTap: () => _pickDropdownOption(
            title: 'Select Country Code',
            type: 'country_code',
            currentName: _viewModel.countryCode,
            onSelected: (opt) => _viewModel.setCountryCode(opt.name),
          ),
        );
      case 'source_name':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: _viewModel.sourceOption?.name,
          placeholder: 'Select source',
          metrics: m,
          onTap: () => _pickDropdownOption(
            title: 'Select Source',
            type: 'source',
            currentName: _viewModel.sourceOption?.name,
            onSelected: _viewModel.setSourceOption,
          ),
        );
      case 'priority_name':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: _viewModel.priorityOption?.name ?? _viewModel.priority.apiName,
          placeholder: 'Select priority',
          metrics: m,
          onTap: () => _pickDropdownOption(
            title: 'Select Priority',
            type: 'priority',
            currentName:
                _viewModel.priorityOption?.name ?? _viewModel.priority.apiName,
            onSelected: _viewModel.setPriorityOption,
          ),
        );
      default:
        return _buildGenericCustomFieldRow(field, m);
    }
  }

  Widget _buildGenericCustomFieldRow(
    CustomFieldDefinition field,
    _NewBookingMetrics m,
  ) {
    final currentValue = _viewModel.customFieldValues[field.fieldName];
    final optionLabels = field.options.map((o) => o.optionLabel).toList();

    switch (field.fieldType) {
      case 'dropdown':
      case 'radio':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: currentValue?.toString(),
          placeholder: 'Select',
          metrics: m,
          onTap: () => _pickStaticOption(
            title: field.fieldLabel,
            options: optionLabels,
            current: currentValue?.toString(),
            onSelected: (val) =>
                _viewModel.setCustomFieldValue(field.fieldName, val),
          ),
        );
      case 'multiselect':
      case 'checkbox':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: currentValue?.toString().isNotEmpty == true
              ? currentValue.toString()
              : null,
          placeholder: 'Select',
          metrics: m,
          onTap: () => _pickStaticMultiOption(
            title: field.fieldLabel,
            options: optionLabels,
            currentCsv: currentValue?.toString(),
            onSaved: (csv) =>
                _viewModel.setCustomFieldValue(field.fieldName, csv),
          ),
        );
      case 'date':
        return _StackedSelectField(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          value: currentValue?.toString(),
          placeholder: 'YYYY-MM-DD',
          metrics: m,
          onTap: () async {
            final parsed = currentValue != null
                ? DateTime.tryParse(currentValue.toString())
                : null;
            final picked = await _showThemedDatePicker(initial: parsed);
            if (picked == null || !mounted) return;
            _viewModel.setCustomFieldValue(
              field.fieldName,
              _formatDateYmd(picked),
            );
          },
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FieldLabel(
              label: field.fieldLabel,
              isRequired: field.isRequired,
              fontSize: m.smallFont,
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextFormField(
                initialValue: currentValue?.toString() ?? '',
                maxLines: field.fieldType == 'textarea' ? 3 : 1,
                keyboardType: field.fieldType == 'number'
                    ? TextInputType.number
                    : TextInputType.text,
                onChanged: (val) =>
                    _viewModel.setCustomFieldValue(field.fieldName, val),
                style: TextStyle(
                  fontSize: m.bodyFont,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter ${field.fieldLabel}',
                  hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: m.bodyFont,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildStatusAndAssignmentSection(_NewBookingMetrics m) {
    final rule = _viewModel.statusRule;

    return _SectionCard(
      title: 'Status & assignment',
      icon: CupertinoIcons.sparkles,
      accentColor: AppColors.primary,
      expanded: _viewModel.statusExpanded,
      onToggle: () {
        HapticFeedback.selectionClick();
        _viewModel.toggleStatusExpanded();
      },
      metrics: m,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: m.rowPaddingV * 0.5),
            child: Row(
              children: [
                const Expanded(
                  child: _FieldLabel(
                    label: 'Status',
                    isRequired: true,
                    fontSize: 14,
                  ),
                ),
                TactileScale(
                  onTap: () => _pickDropdownOption(
                    title: 'Select Status',
                    type: 'lead_status',
                    currentName: _viewModel.status,
                    onSelected: _viewModel.setStatus,
                  ),
                  enableHaptic: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryBorder.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          _viewModel.status,
                          style: TextStyle(
                            fontSize: m.smallFont,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          CupertinoIcons.chevron_down,
                          color: AppColors.primary,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Column(
                key: ValueKey(
                  '${rule?.isTransfer ?? 0}_${_viewModel.followUpEnabled}_${rule?.isRemark ?? false}',
                ),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (rule?.showCompany == true) ...[
                    const SizedBox(height: 14),
                    _StackedSelectField(
                      label: 'Company',
                      value: _viewModel.company,
                      placeholder: 'Select company',
                      locked: rule!.lockCompany,
                      metrics: m,
                      onTap: rule.lockCompany
                          ? null
                          : () => _pickDropdownOption(
                              title: 'Select Company',
                              type: 'company',
                              currentName: _viewModel.company,
                              onSelected: _viewModel.setCompany,
                            ),
                    ),
                  ],
                  if (rule?.showBranch == true) ...[
                    const SizedBox(height: 14),
                    _StackedSelectField(
                      label: 'Branch',
                      value: _viewModel.branch,
                      placeholder: 'Select branch',
                      locked: rule!.lockBranch,
                      metrics: m,
                      onTap: rule.lockBranch
                          ? null
                          : () => _pickDropdownOption(
                              title: 'Select Branch',
                              type: 'branch',
                              parentId: _viewModel.companyOption?.id,
                              currentName: _viewModel.branch,
                              onSelected: _viewModel.setBranch,
                            ),
                    ),
                  ],
                  if (rule?.showDepartment == true) ...[
                    const SizedBox(height: 14),
                    _StackedSelectField(
                      label: 'Department',
                      value: _viewModel.department,
                      placeholder: 'Select department',
                      locked: rule!.lockDepartment,
                      metrics: m,
                      onTap: rule.lockDepartment
                          ? null
                          : () => _pickDropdownOption(
                              title: 'Select Department',
                              type: 'department',
                              parentId: _viewModel.branchOption?.id,
                              currentName: _viewModel.department,
                              onSelected: _viewModel.setDepartment,
                            ),
                    ),
                  ],
                  if (rule?.showEmployee == true) ...[
                    const SizedBox(height: 14),
                    _StackedSelectField(
                      label: 'Employee',
                      value: _viewModel.assignedTo,
                      placeholder: 'Select employee',
                      metrics: m,
                      onTap: () => _pickDropdownOption(
                        title: 'Select Employee',
                        type: 'user',
                        parentId: _viewModel.departmentOption?.id,
                        currentName: _viewModel.assignedTo,
                        onSelected: _viewModel.setAssignedTo,
                      ),
                    ),
                  ],
                  if (_viewModel.followUpEnabled) ...[
                    const SizedBox(height: 14),
                    _StackedSelectField(
                      label: 'Follow Up Date',
                      value: _viewModel.followUpDateTime == null
                          ? null
                          : _formatDateYmd(_viewModel.followUpDateTime),
                      placeholder: 'YYYY-MM-DD',
                      trailingIcon: CupertinoIcons.calendar,
                      metrics: m,
                      onTap: _pickFollowUpDate,
                    ),
                  ],
                  if (rule?.isRemark == true) ...[
                    const SizedBox(height: 14),
                    _StackedTextField(
                      label: 'Remark / Note',
                      hint: rule!.isLossStatus
                          ? 'Enter loss reason'
                          : 'Add remark...',
                      controller: _remarkController,
                      metrics: m,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoteDropdownBody extends StatefulWidget {
  const _RemoteDropdownBody({
    required this.fetch,
    required this.isSelected,
    required this.onTapOption,
    this.multiSelect = false,
  });

  final Future<List<DropdownOption>> Function(String? search) fetch;
  final bool Function(DropdownOption option) isSelected;
  final ValueChanged<DropdownOption> onTapOption;
  final bool multiSelect;

  @override
  State<_RemoteDropdownBody> createState() => _RemoteDropdownBodyState();
}

class _RemoteDropdownBodyState extends State<_RemoteDropdownBody> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<DropdownOption> _options = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(null);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load(String? search) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.fetch(search);
      if (!mounted) return;
      setState(() {
        _options = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load options';
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _load(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(
                  CupertinoIcons.search,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        if (_loading)
          const _DropdownListSkeleton()
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _error!,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          )
        else if (_options.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No options found',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _options.length,
              itemBuilder: (context, index) {
                final option = _options[index];
                final selected = widget.isSelected(option);

                if (widget.multiSelect) {
                  return CheckboxListTile(
                    value: selected,
                    activeColor: AppColors.primary,
                    checkboxShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    title: Text(
                      option.name,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    onChanged: (_) => widget.onTapOption(option),
                  );
                }

                return ListTile(
                  title: Text(
                    option.name,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(
                          CupertinoIcons.checkmark_alt,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () => widget.onTapOption(option),
                );
              },
            ),
          ),
      ],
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
                  Text(
                    expanded ? 'Hide' : 'Show',
                    style: TextStyle(
                      fontSize: metrics.smallFont - 0.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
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



class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.isRequired = false,
    this.fontSize = 13,
    this.fontWeight = FontWeight.w600,
  });

  final String label;
  final bool isRequired;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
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
    );
  }
}

class _StackedTextField extends StatelessWidget {
  const _StackedTextField({
    this.label,
    this.isRequired = false,
    required this.hint,
    required this.controller,
    required this.metrics,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.fillColor = AppColors.surfaceMuted,
  });

  final String? label;
  final bool isRequired;
  final String hint;
  final TextEditingController controller;
  final _NewBookingMetrics metrics;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final int maxLines;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          _FieldLabel(
            label: label!,
            isRequired: isRequired,
            fontSize: metrics.smallFont,
          ),
          const SizedBox(height: 6),
        ],
        Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            maxLines: maxLines,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneWithCodeField extends StatelessWidget {
  const _PhoneWithCodeField({
    required this.label,
    required this.countryCode,
    required this.controller,
    required this.metrics,
    required this.onTapCountryCode,
  });

  final String label;
  final String countryCode;
  final TextEditingController controller;
  final _NewBookingMetrics metrics;
  final VoidCallback onTapCountryCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(
          label: label,
          isRequired: true,
          fontSize: metrics.smallFont,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Material(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onTapCountryCode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        countryCode,
                        style: TextStyle(
                          fontSize: metrics.bodyFont,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        CupertinoIcons.chevron_down,
                        size: 13,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: TextStyle(
                    fontSize: metrics.bodyFont,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: '10-digit mobile number',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: metrics.bodyFont,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StackedSelectField extends StatelessWidget {
  const _StackedSelectField({
    required this.label,
    this.isRequired = false,
    required this.value,
    required this.placeholder,
    required this.metrics,
    required this.onTap,
    this.locked = false,
    this.trailingIcon,
  });

  final String label;
  final bool isRequired;
  final String? value;
  final String placeholder;
  final _NewBookingMetrics metrics;
  final VoidCallback? onTap;
  final bool locked;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final icon = locked
        ? CupertinoIcons.lock_fill
        : (trailingIcon ?? CupertinoIcons.chevron_forward);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(
          label: label,
          isRequired: isRequired,
          fontSize: metrics.smallFont,
        ),
        const SizedBox(height: 6),
        Material(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value ?? placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: metrics.bodyFont,
                        color: value == null
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        fontWeight: value == null
                            ? FontWeight.w400
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    icon,
                    size: metrics.iconSize - 2,
                    color: trailingIcon != null && !locked
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

class _FormSectionSkeleton extends StatelessWidget {
  const _FormSectionSkeleton({required this.metrics});

  final _NewBookingMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        metrics.cardPaddingH,
        metrics.cardPaddingV,
        metrics.cardPaddingH,
        metrics.cardPaddingV,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(metrics.cardRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              SkeletonBox(width: 28, height: 28, borderRadius: 8),
              SizedBox(width: 10),
              SkeletonBox(width: 130, height: 16, borderRadius: 6),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const _RowDivider(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
              child: Row(
                children: [
                  SkeletonBox(
                    width: metrics.labelWidth * 0.85,
                    height: 14,
                    borderRadius: 6,
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: SkeletonBox(
                      width: double.infinity,
                      height: 16,
                      borderRadius: 6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DropdownListSkeleton extends StatelessWidget {
  const _DropdownListSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final width = index.isEven ? 180.0 : 140.0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                SkeletonBox(width: width, height: 15, borderRadius: 6),
              ],
            ),
          );
        }),
      ),
    );
  }
}
