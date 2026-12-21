import 'dart:async';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/responsive.dart';
import '../widgets/calendar_dropdown.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/tactile_scale.dart';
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
      labelWidth = Responsive.w(0.26, min: 86, max: 118),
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

  String? _openCalendarKey;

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

  static const int _dropdownThreshold = 10;

  RelativeRect _menuPositionFromContext(BuildContext anchorContext) {
    final box = anchorContext.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(anchorContext).context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) {
      return const RelativeRect.fromLTRB(24, 160, 24, 0);
    }
    final bottomRight = box.localToGlobal(
      box.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    final right = (overlay.size.width - bottomRight.dx).clamp(
      0.0,
      overlay.size.width,
    );
    final left = bottomRight.dx.clamp(0.0, overlay.size.width);
    return RelativeRect.fromLTRB(left, bottomRight.dy + 2, right, 0);
  }

  Future<T?> _showAnchoredSingleMenu<T>({
    required BuildContext anchorContext,
    required List<T> items,
    required String Function(T item) labelOf,
    required bool Function(T item) isSelected,
  }) {
    return showMenu<T>(
      context: anchorContext,
      position: _menuPositionFromContext(anchorContext),
      color: AppColors.surface,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      constraints: const BoxConstraints(
        minWidth: 150,
        maxWidth: 250,
        maxHeight: 320,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      items: items.map((item) {
        final selected = isSelected(item);
        return PopupMenuItem<T>(
          value: item,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  labelOf(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                const Icon(
                  CupertinoIcons.checkmark_alt,
                  size: 15,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _showAnchoredMultiMenu<T>({
    required BuildContext anchorContext,
    required List<T> items,
    required String Function(T item) labelOf,
    required bool Function(T item) isSelected,
    required void Function(T item) onToggle,
    required VoidCallback onDone,
  }) async {
    await showMenu<void>(
      context: anchorContext,
      position: _menuPositionFromContext(anchorContext),
      color: AppColors.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      constraints: const BoxConstraints(minWidth: 230, maxWidth: 290),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      items: [
        PopupMenuItem<void>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: StatefulBuilder(
            builder: (menuCtx, setMenuState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: items.map((item) {
                          final checked = isSelected(item);
                          return InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setMenuState(() => onToggle(item));
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    checked
                                        ? CupertinoIcons.checkmark_square_fill
                                        : CupertinoIcons.square,
                                    size: 19,
                                    color: checked
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      labelOf(item),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: checked
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: checked
                                            ? AppColors.primaryDark
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.surfaceMuted),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(menuCtx);
                        onDone();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: const StadiumBorder(),
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<List<DropdownOption>?> _resolveOptionsForPicker({
    required String type,
    String? parentId,
  }) async {
    final cached = _viewModel.cachedDropdownOptions(type, parentId: parentId);
    if (cached != null) return cached;
    try {
      return await _viewModel.getDropdownOptions(
        type: type,
        parentId: parentId,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDropdownOption({
    required String title,
    required String type,
    String? parentId,
    String? currentName,
    BuildContext? anchorContext,
    required ValueChanged<DropdownOption> onSelected,
  }) async {
    final options = await _resolveOptionsForPicker(
      type: type,
      parentId: parentId,
    );
    if (!mounted) return;

    if (options != null &&
        options.isNotEmpty &&
        options.length <= _dropdownThreshold &&
        anchorContext != null &&
        anchorContext.mounted) {
      final picked = await _showAnchoredSingleMenu<DropdownOption>(
        anchorContext: anchorContext,
        items: options,
        labelOf: (o) => o.name,
        isSelected: (o) => o.name == currentName,
      );
      if (picked != null && mounted) {
        HapticFeedback.selectionClick();
        onSelected(picked);
      }
      return;
    }

    await _showPickerSheet(
      title: title,
      bodyBuilder: (sheetContext) => _RemoteDropdownBody(
        fetch: (search) {
          if (search == null || search.trim().isEmpty) {
            return _viewModel.getDropdownOptions(
              type: type,
              parentId: parentId,
            );
          }
          return _viewModel.fetchDropdownOptions(
            type: type,
            parentId: parentId,
            search: search,
          );
        },
        isSelected: (option) => option.name == currentName,
        onTapOption: (option) {
          HapticFeedback.selectionClick();
          onSelected(option);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  Future<void> _pickMultiEnquiry({BuildContext? anchorContext}) async {
    final tempSelected = List<DropdownOption>.from(
      _viewModel.enquiryForOptions,
    );
    final options = await _resolveOptionsForPicker(type: 'enquiry_for');
    if (!mounted) return;

    if (options != null &&
        options.isNotEmpty &&
        options.length <= _dropdownThreshold &&
        anchorContext != null &&
        anchorContext.mounted) {
      await _showAnchoredMultiMenu<DropdownOption>(
        anchorContext: anchorContext,
        items: options,
        labelOf: (o) => o.name,
        isSelected: (option) =>
            tempSelected.any((e) => e.id == option.id || e.name == option.name),
        onToggle: (option) {
          final idx = tempSelected.indexWhere(
            (e) => e.id == option.id || e.name == option.name,
          );
          if (idx >= 0) {
            tempSelected.removeAt(idx);
          } else {
            tempSelected.add(option);
          }
        },
        onDone: () => _viewModel.setEnquiryForList(tempSelected),
      );
      return;
    }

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
                    fetch: (search) {
                      if (search == null || search.trim().isEmpty) {
                        return _viewModel.getDropdownOptions(
                          type: 'enquiry_for',
                        );
                      }
                      return _viewModel.fetchDropdownOptions(
                        type: 'enquiry_for',
                        search: search,
                      );
                    },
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
    BuildContext? anchorContext,
    required ValueChanged<String> onSelected,
  }) async {
    if (options.isNotEmpty &&
        options.length <= _dropdownThreshold &&
        anchorContext != null &&
        anchorContext.mounted) {
      final picked = await _showAnchoredSingleMenu<String>(
        anchorContext: anchorContext,
        items: options,
        labelOf: (o) => o,
        isSelected: (o) => o == current,
      );
      if (picked != null && mounted) {
        HapticFeedback.selectionClick();
        onSelected(picked);
      }
      return;
    }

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
    BuildContext? anchorContext,
    required ValueChanged<String> onSaved,
  }) async {
    final selected = (currentCsv ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    if (options.isNotEmpty &&
        options.length <= _dropdownThreshold &&
        anchorContext != null &&
        anchorContext.mounted) {
      await _showAnchoredMultiMenu<String>(
        anchorContext: anchorContext,
        items: options,
        labelOf: (o) => o,
        isSelected: selected.contains,
        onToggle: (option) {
          if (selected.contains(option)) {
            selected.remove(option);
          } else {
            selected.add(option);
          }
        },
        onDone: () => onSaved(selected.join(', ')),
      );
      return;
    }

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
              leadingWidth: m.backButtonSize + m.pagePaddingH + 4,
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
                child: AnimatedSwitcher(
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
                      ? _NewBookingSkeleton(
                          key: const ValueKey('loading'),
                          metrics: m,
                        )
                      : Column(
                          key: ValueKey(
                            'form_${_viewModel.customSections.length}',
                          ),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildMainFormCard(m),
                            SizedBox(height: m.sectionGap),
                            _buildStatusAndAssignmentSection(m),
                            SizedBox(height: m.sectionGap),
                            _buildPriorityCard(_findPriorityField(), m),
                            SizedBox(height: m.sectionGap * 1.2),
                            _buildSaveButton(m),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  CustomFieldDefinition? _findPriorityField() {
    for (final section in _viewModel.customSections) {
      for (final field in section.fields) {
        if (field.fieldName == 'priority_name') return field;
      }
    }
    return null;
  }

  Widget _buildMainFormCard(_NewBookingMetrics m) {
    final fields = <CustomFieldDefinition>[];
    for (final section in _viewModel.customSections) {
      final hasPhone = section.fields.any((f) => f.fieldName == 'phone');
      for (final f in section.fields) {
        if (f.fieldName == 'priority_name') continue;
        if (hasPhone && f.fieldName == 'country_code') continue;
        fields.add(f);
      }
    }

    int fieldRank(CustomFieldDefinition f) {
      if (f.fieldName == 'lead_name') return 0;
      if (f.fieldName == 'phone') return 1;
      if (f.isRequired) return 2;
      if (f.fieldName == 'email') return 3;
      if (f.fieldName == 'source_name') return 4;
      if (f.fieldName == 'address') return 5;
      return 6;
    }

    final indexed = fields.asMap().entries.toList()
      ..sort((a, b) {
        final cmp = fieldRank(a.value).compareTo(fieldRank(b.value));
        return cmp != 0 ? cmp : a.key.compareTo(b.key);
      });
    final ordered = indexed.map((e) => e.value).toList();

    final rows = ordered.isNotEmpty
        ? ordered.map((f) => _buildDynamicFieldRow(f, m)).toList()
        : _buildFallbackRows(m);

    return _GroupedCard(
      metrics: m,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEnquirySection(m),
          for (final row in rows) ...[const _RowDivider(), row],
        ],
      ),
    );
  }

  Widget _buildEnquirySection(_NewBookingMetrics m) {
    final selectedOptions = _viewModel.enquiryForOptions;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: m.cardPaddingH,
        vertical: m.cardPaddingV * 0.9,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: _FieldLabel(
                  label: 'Enquiry for',
                  isRequired: true,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Builder(
                builder: (anchorCtx) => TactileScale(
                  onTap: () => _pickMultiEnquiry(anchorContext: anchorCtx),
                  enableHaptic: true,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
                    child: Text(
                      '+ Add',
                      style: TextStyle(
                        fontSize: m.bodyFont,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (selectedOptions.isNotEmpty) ...[
            SizedBox(height: Responsive.r(8, min: 6, max: 12)),
            Wrap(
              alignment: WrapAlignment.start,
              spacing: Responsive.r(6, min: 4, max: 8),
              runSpacing: Responsive.r(6, min: 4, max: 8),
              children: selectedOptions
                  .map(
                    (opt) => Builder(
                      builder: (anchorCtx) => TactileScale(
                        onTap: () =>
                            _pickMultiEnquiry(anchorContext: anchorCtx),
                        enableHaptic: true,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth:
                                (Responsive.width.clamp(0, 520) -
                                    m.pagePaddingH * 2 -
                                    m.cardPaddingH * 2) *
                                0.48,
                          ),
                          padding: EdgeInsets.fromLTRB(
                            Responsive.r(10, min: 8, max: 12),
                            Responsive.r(5, min: 4, max: 6),
                            Responsive.r(8, min: 6, max: 10),
                            Responsive.r(5, min: 4, max: 6),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(
                              Responsive.r(18, min: 14, max: 20),
                            ),
                            border: Border.all(
                              color: AppColors.primaryBorder.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  opt.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(
                                      12,
                                      min: 10.5,
                                      max: 13.5,
                                    ),
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  final updated = _viewModel.enquiryForOptions
                                      .where((e) => e.id != opt.id)
                                      .toList();
                                  _viewModel.setEnquiryForList(updated);
                                },
                                child: const Icon(
                                  CupertinoIcons.xmark,
                                  size: 12,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildFallbackRows(_NewBookingMetrics m) {
    return [
      _InlineTextRow(
        label: 'Lead name',
        isRequired: true,
        hint: 'Full name',
        controller: _nameController,
        metrics: m,
        textCapitalization: TextCapitalization.words,
      ),
      Builder(
        builder: (anchorCtx) => _InlinePhoneRow(
          label: 'Phone number',
          countryCode: _viewModel.countryCode,
          controller: _phoneController,
          metrics: m,
          onTapCountryCode: () => _pickDropdownOption(
            title: 'Select Country Code',
            type: 'country_code',
            currentName: _viewModel.countryCode,
            anchorContext: anchorCtx,
            onSelected: (opt) => _viewModel.setCountryCode(opt.name),
          ),
        ),
      ),
      _InlineTextRow(
        label: 'Email address',
        hint: 'Optional',
        controller: _emailController,
        metrics: m,
        keyboardType: TextInputType.emailAddress,
      ),
      Builder(
        builder: (anchorCtx) => _InlineSelectRow(
          label: 'Source',
          value: _viewModel.sourceOption?.name,
          placeholder: 'Optional',
          metrics: m,
          onTap: () => _pickDropdownOption(
            title: 'Select Source',
            type: 'source',
            currentName: _viewModel.sourceOption?.name,
            anchorContext: anchorCtx,
            onSelected: _viewModel.setSourceOption,
          ),
        ),
      ),
      _InlineTextRow(
        label: 'Address',
        hint: 'Optional',
        controller: _addressController,
        metrics: m,
        maxLines: 2,
        textInputAction: TextInputAction.done,
      ),
    ];
  }

  Widget _buildPriorityCard(
    CustomFieldDefinition? field,
    _NewBookingMetrics m,
  ) {
    final priorityName =
        _viewModel.priorityOption?.name ?? _viewModel.priority.apiName;
    final color = switch (priorityName.toLowerCase()) {
      'high' => const Color(0xFFEF4444),
      'low' => const Color(0xFF10B981),
      _ => const Color(0xFFF59E0B),
    };

    return _GroupedCard(
      metrics: m,
      padding: EdgeInsets.symmetric(
        horizontal: m.cardPaddingH,
        vertical: m.cardPaddingV * 0.8,
      ),
      child: Row(
        children: [
          Expanded(
            child: _FieldLabel(
              label: field?.fieldLabel ?? 'Priority',
              isRequired: field?.isRequired ?? false,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Builder(
            builder: (anchorCtx) => TactileScale(
              onTap: () => _pickDropdownOption(
                title: 'Select Priority',
                type: 'priority',
                currentName: priorityName,
                anchorContext: anchorCtx,
                onSelected: _viewModel.setPriorityOption,
              ),
              enableHaptic: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      priorityName,
                      style: TextStyle(
                        fontSize: m.smallFont,
                        fontWeight: FontWeight.w600,
                        color: color == const Color(0xFFF59E0B)
                            ? const Color(0xFF92400E)
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      CupertinoIcons.chevron_down,
                      size: 13,
                      color: color == const Color(0xFFF59E0B)
                          ? const Color(0xFF92400E)
                          : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(_NewBookingMetrics m) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: _viewModel.isSaving ? null : _save,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.65),
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: _viewModel.isSaving
            ? const CupertinoActivityIndicator(color: Colors.white, radius: 10)
            : Text(
                'Save lead',
                style: TextStyle(
                  fontSize: m.sectionFont,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildDynamicFieldRow(
    CustomFieldDefinition field,
    _NewBookingMetrics m,
  ) {
    switch (field.fieldName) {
      case 'lead_name':
        return _InlineTextRow(
          label: field.fieldLabel,
          isRequired: true,
          hint: 'Full name',
          controller: _nameController,
          metrics: m,
          textCapitalization: TextCapitalization.words,
        );
      case 'phone':
        return Builder(
          builder: (anchorCtx) => _InlinePhoneRow(
            label: field.fieldLabel,
            countryCode: _viewModel.countryCode,
            controller: _phoneController,
            metrics: m,
            onTapCountryCode: () => _pickDropdownOption(
              title: 'Select Country Code',
              type: 'country_code',
              currentName: _viewModel.countryCode,
              anchorContext: anchorCtx,
              onSelected: (opt) => _viewModel.setCountryCode(opt.name),
            ),
          ),
        );
      case 'email':
        return _InlineTextRow(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          hint: field.isRequired ? 'name@company.in' : 'Optional',
          controller: _emailController,
          metrics: m,
          keyboardType: TextInputType.emailAddress,
        );
      case 'address':
        return _InlineTextRow(
          label: field.fieldLabel,
          isRequired: field.isRequired,
          hint: field.isRequired ? 'Street, city' : 'Optional',
          controller: _addressController,
          metrics: m,
          maxLines: 2,
          textInputAction: TextInputAction.newline,
        );
      case 'country_code':
        return Builder(
          builder: (anchorCtx) => _InlineSelectRow(
            label: field.fieldLabel,
            isRequired: field.isRequired,
            value: _viewModel.countryCode,
            placeholder: '+91',
            metrics: m,
            onTap: () => _pickDropdownOption(
              title: 'Select Country Code',
              type: 'country_code',
              currentName: _viewModel.countryCode,
              anchorContext: anchorCtx,
              onSelected: (opt) => _viewModel.setCountryCode(opt.name),
            ),
          ),
        );
      case 'source_name':
        return Builder(
          builder: (anchorCtx) => _InlineSelectRow(
            label: field.fieldLabel,
            isRequired: field.isRequired,
            value: _viewModel.sourceOption?.name,
            placeholder: field.isRequired ? 'Select source' : 'Optional',
            metrics: m,
            onTap: () => _pickDropdownOption(
              title: 'Select Source',
              type: 'source',
              currentName: _viewModel.sourceOption?.name,
              anchorContext: anchorCtx,
              onSelected: _viewModel.setSourceOption,
            ),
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
        return Builder(
          builder: (anchorCtx) => _InlineSelectRow(
            label: field.fieldLabel,
            isRequired: field.isRequired,
            value: currentValue?.toString(),
            placeholder: 'Select',
            metrics: m,
            onTap: () => _pickStaticOption(
              title: field.fieldLabel,
              options: optionLabels,
              current: currentValue?.toString(),
              anchorContext: anchorCtx,
              onSelected: (val) =>
                  _viewModel.setCustomFieldValue(field.fieldName, val),
            ),
          ),
        );
      case 'multiselect':
      case 'checkbox':
        return Builder(
          builder: (anchorCtx) => _InlineSelectRow(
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
              anchorContext: anchorCtx,
              onSaved: (csv) =>
                  _viewModel.setCustomFieldValue(field.fieldName, csv),
            ),
          ),
        );
      case 'date':
        final isOpen = _openCalendarKey == field.fieldName;
        final parsed = currentValue != null
            ? DateTime.tryParse(currentValue.toString())
            : null;
        final displayDate = parsed != null
            ? formatDateDmy(parsed)
            : (currentValue?.toString().isNotEmpty == true
                  ? formatDateDmyFromString(currentValue.toString())
                  : null);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InlineSelectRow(
              label: field.fieldLabel,
              isRequired: field.isRequired,
              value: displayDate,
              placeholder: 'DD-MM-YYYY',
              trailingIcon: isOpen
                  ? CupertinoIcons.chevron_up
                  : CupertinoIcons.calendar,
              metrics: m,
              onTap: () => setState(
                () => _openCalendarKey = isOpen ? null : field.fieldName,
              ),
            ),
            InlineCalendarDropdown(
              expanded: isOpen,
              initialDate: parsed,
              margin: EdgeInsets.fromLTRB(
                m.cardPaddingH,
                0,
                m.cardPaddingH,
                m.cardPaddingV * 0.6,
              ),
              onDateSelected: (picked) {
                setState(() => _openCalendarKey = null);
                _viewModel.setCustomFieldValue(
                  field.fieldName,
                  _formatDateYmd(picked),
                );
              },
              onCancel: () => setState(() => _openCalendarKey = null),
            ),
          ],
        );
      default:
        return Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.symmetric(
            horizontal: m.cardPaddingH,
            vertical: m.rowPaddingV,
          ),
          child: Row(
            children: [
              _FieldLabel(
                label: field.fieldLabel,
                isRequired: field.isRequired,
                fontSize: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: currentValue?.toString() ?? '',
                  textAlign: TextAlign.end,
                  maxLines: field.fieldType == 'textarea' ? 2 : 1,
                  keyboardType: field.fieldType == 'number'
                      ? TextInputType.number
                      : TextInputType.text,
                  onChanged: (val) =>
                      _viewModel.setCustomFieldValue(field.fieldName, val),
                  style: TextStyle(
                    fontSize: m.bodyFont,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter ${field.fieldLabel}',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: m.bodyFont,
                      fontWeight: FontWeight.w400,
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

  Widget _buildStatusAndAssignmentSection(_NewBookingMetrics m) {
    final rule = _viewModel.statusRule;

    return _GroupedCard(
      metrics: m,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: m.cardPaddingH,
              vertical: m.cardPaddingV * 0.8,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: _FieldLabel(
                    label: 'Status',
                    isRequired: true,
                    fontSize: 14,
                  ),
                ),
                Builder(
                  builder: (anchorCtx) => TactileScale(
                    onTap: () => _pickDropdownOption(
                      title: 'Select Status',
                      type: 'lead_status',
                      currentName: _viewModel.status,
                      anchorContext: anchorCtx,
                      onSelected: _viewModel.setStatus,
                    ),
                    enableHaptic: true,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 108),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryBorder.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _viewModel.status,
                            style: TextStyle(
                              fontSize: m.smallFont,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            CupertinoIcons.chevron_down,
                            color: AppColors.primaryDark,
                            size: 13,
                          ),
                        ],
                      ),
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
                    const _RowDivider(),
                    Builder(
                      builder: (anchorCtx) => _InlineSelectRow(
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
                                anchorContext: anchorCtx,
                                onSelected: _viewModel.setCompany,
                              ),
                      ),
                    ),
                  ],
                  if (rule?.showBranch == true) ...[
                    const _RowDivider(),
                    Builder(
                      builder: (anchorCtx) => _InlineSelectRow(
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
                                anchorContext: anchorCtx,
                                onSelected: _viewModel.setBranch,
                              ),
                      ),
                    ),
                  ],
                  if (rule?.showDepartment == true) ...[
                    const _RowDivider(),
                    Builder(
                      builder: (anchorCtx) => _InlineSelectRow(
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
                                anchorContext: anchorCtx,
                                onSelected: _viewModel.setDepartment,
                              ),
                      ),
                    ),
                  ],
                  if (rule?.showEmployee == true) ...[
                    const _RowDivider(),
                    Builder(
                      builder: (anchorCtx) => _InlineSelectRow(
                        label: 'Employee',
                        value: _viewModel.assignedTo,
                        placeholder: 'Select employee',
                        metrics: m,
                        onTap: () => _pickDropdownOption(
                          title: 'Select Employee',
                          type: 'user',
                          parentId: _viewModel.departmentOption?.id,
                          currentName: _viewModel.assignedTo,
                          anchorContext: anchorCtx,
                          onSelected: _viewModel.setAssignedTo,
                        ),
                      ),
                    ),
                  ],
                  if (_viewModel.followUpEnabled) ...[
                    const _RowDivider(),
                    _InlineSelectRow(
                      label: 'Follow Up Date',
                      value: _viewModel.followUpDateTime == null
                          ? null
                          : formatDateDmy(_viewModel.followUpDateTime),
                      placeholder: 'DD-MM-YYYY',
                      trailingIcon: _openCalendarKey == '__follow_up__'
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.calendar,
                      metrics: m,
                      onTap: () => setState(() {
                        _openCalendarKey = _openCalendarKey == '__follow_up__'
                            ? null
                            : '__follow_up__';
                      }),
                    ),
                    InlineCalendarDropdown(
                      expanded: _openCalendarKey == '__follow_up__',
                      initialDate: _viewModel.followUpDateTime,
                      margin: EdgeInsets.fromLTRB(
                        m.cardPaddingH,
                        0,
                        m.cardPaddingH,
                        m.cardPaddingV * 0.6,
                      ),
                      onDateSelected: (picked) {
                        setState(() => _openCalendarKey = null);
                        _viewModel.setFollowUpDateTime(picked);
                      },
                      onCancel: () => setState(() => _openCalendarKey = null),
                    ),
                  ],
                  if (rule?.isRemark == true) ...[
                    const _RowDivider(),
                    _InlineTextRow(
                      label: 'Remark',
                      hint: rule!.isLossStatus
                          ? 'Enter loss reason'
                          : 'Add remark...',
                      controller: _remarkController,
                      metrics: m,
                      maxLines: 2,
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

class _GroupedCard extends StatelessWidget {
  const _GroupedCard({
    required this.metrics,
    required this.child,
    this.padding,
  });

  final _NewBookingMetrics metrics;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(metrics.cardRadius),
        child: child,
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

class _InlineTextRow extends StatelessWidget {
  const _InlineTextRow({
    required this.label,
    this.isRequired = false,
    required this.hint,
    required this.controller,
    required this.metrics,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
  });

  final String label;
  final bool isRequired;
  final String hint;
  final TextEditingController controller;
  final _NewBookingMetrics metrics;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.cardPaddingH,
        vertical: metrics.rowPaddingV,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _FieldLabel(label: label, isRequired: isRequired, fontSize: 14),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              keyboardType: keyboardType,
              textCapitalization: textCapitalization,
              textInputAction: textInputAction,
              minLines: 1,
              maxLines: maxLines,
              style: TextStyle(
                fontSize: metrics.bodyFont,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: metrics.bodyFont,
                  fontWeight: FontWeight.w400,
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

class _InlinePhoneRow extends StatelessWidget {
  const _InlinePhoneRow({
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
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.cardPaddingH,
        vertical: metrics.rowPaddingV,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _FieldLabel(label: label, isRequired: true, fontSize: 14),
          const Spacer(flex: 1),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTapCountryCode,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    countryCode,
                    style: TextStyle(
                      fontSize: metrics.bodyFont,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    CupertinoIcons.chevron_down,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: TextStyle(
                fontSize: metrics.bodyFont,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
              decoration: InputDecoration(
                hintText: '10-digit number',
                hintStyle: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: metrics.bodyFont,
                  fontWeight: FontWeight.w400,
                  height: 1.2,
                ),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineSelectRow extends StatelessWidget {
  const _InlineSelectRow({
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
        : (trailingIcon ?? CupertinoIcons.chevron_down);

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(
          horizontal: metrics.cardPaddingH,
          vertical: metrics.rowPaddingV,
        ),
        child: Row(
          children: [
            _FieldLabel(label: label, isRequired: isRequired, fontSize: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        value ?? placeholder,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: metrics.bodyFont,
                          color: value == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          fontWeight: value == null
                              ? FontWeight.w400
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      icon,
                      size: 13,
                      color: trailingIcon != null && !locked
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

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppColors.surfaceMuted);
  }
}

class _NewBookingSkeleton extends StatelessWidget {
  const _NewBookingSkeleton({super.key, required this.metrics});

  final _NewBookingMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final rowWidths = [86.0, 118.0, 132.0, 102.0, 96.0];
    final labelWidths = [84.0, 56.0, 98.0, 54.0, 62.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GroupedCard(
          metrics: metrics,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.cardPaddingH,
                  vertical: metrics.cardPaddingV * 0.9,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SkeletonBox(width: 82, height: 14, borderRadius: 6),
                        SkeletonBox(width: 44, height: 14, borderRadius: 6),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SkeletonBox(width: 112, height: 28, borderRadius: 20),
                        SizedBox(width: 8),
                        SkeletonBox(width: 86, height: 28, borderRadius: 20),
                      ],
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < rowWidths.length; i++) ...[
                const _RowDivider(),
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.cardPaddingH,
                    vertical: metrics.rowPaddingV,
                  ),
                  child: Row(
                    children: [
                      SkeletonBox(
                        width: labelWidths[i],
                        height: 14,
                        borderRadius: 6,
                      ),
                      const Spacer(),
                      if (i == 1) ...[
                        const SkeletonBox(
                          width: 42,
                          height: 14,
                          borderRadius: 6,
                        ),
                        const SizedBox(width: 24),
                      ],
                      SkeletonBox(
                        width: rowWidths[i],
                        height: 14,
                        borderRadius: 6,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: metrics.sectionGap),
        _GroupedCard(
          metrics: metrics,
          padding: EdgeInsets.symmetric(
            horizontal: metrics.cardPaddingH,
            vertical: metrics.cardPaddingV * 0.8,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 56, height: 14, borderRadius: 6),
              SkeletonBox(width: 82, height: 30, borderRadius: 20),
            ],
          ),
        ),
        SizedBox(height: metrics.sectionGap),
        _GroupedCard(
          metrics: metrics,
          padding: EdgeInsets.symmetric(
            horizontal: metrics.cardPaddingH,
            vertical: metrics.cardPaddingV * 0.8,
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 58, height: 14, borderRadius: 6),
              SkeletonBox(width: 96, height: 30, borderRadius: 20),
            ],
          ),
        ),
        SizedBox(height: metrics.sectionGap * 1.2),
        const SkeletonBox(width: double.infinity, height: 50, borderRadius: 25),
      ],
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
